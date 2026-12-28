Use HelpDeskDB;


INSERT INTO Department (department_name, location) VALUES
('IT', 'Building A'),
('HR', 'Building B'),
('Finance', 'Building B');

INSERT INTO Team (department_id, team_name) VALUES
(1, 'Network Support'),
(1, 'Hardware Support');

INSERT INTO Role (role_name) VALUES
('Admin'),
('Technician'),
('Employee');

INSERT INTO [User] (role_id, department_id, first_name, last_name, email, password_hash, phone) VALUES
(1, 1, 'Sara',   'Ali',    'sara@example.com',   'demo_hash_1', '90000001'),
(2, 1, 'Ahmed',  'Said',   'ahmed@example.com',  'demo_hash_2', '90000002'),
(2, 1, 'Khalid', 'Nasser', 'khalid@example.com', 'demo_hash_3', NULL),
(3, 2, 'Fatma',  'Salim',  'fatma@example.com',  'demo_hash_4', '90000004'),
(3, 3, 'John',   'Smith',  'john@example.com',   'demo_hash_5', NULL);

INSERT INTO Team_member (team_id, user_id, team_role) VALUES
(1, 2, 'Lead'),
(2, 3, 'Lead'),
(2, 2, 'Member');

INSERT INTO Asset (asset_tag, asset_type, serial_number, model, status, assigned_to, purchased_at) VALUES
('LAP-001', 'Laptop',  'SN1001', 'Dell Latitude', 'ASSIGNED',  4,    '2025-03-10'),
('LAP-002', 'Laptop',  'SN1002', 'HP EliteBook',  'ASSIGNED',  5,    '2025-06-15'),
('PRN-001', 'Printer', 'SN2001', 'Canon LBP',     'IN_REPAIR', NULL, '2024-01-20'),
('MON-001', 'Monitor', 'SN3001', 'LG 24-inch',    'IN_STOCK',  NULL, '2026-02-05');

INSERT INTO Ticket (ticket_number, requester_id, team_id, asset_id, description, priority, status, created_at, closed_at) VALUES
('TCK-001', 4, 2,    1,    'Laptop will not turn on', 'HIGH',   'IN_PROGRESS', '2026-12-20T09:00:00', NULL),
('TCK-002', 5, 1,    NULL, 'Wi-Fi keeps dropping',    'MEDIUM', 'CLOSED',      '2026-12-21T10:00:00', '2026-12-21T12:00:00'),
('TCK-003', 4, NULL, 3,    'Printer paper jam',       'LOW',    'OPEN',        '2026-12-27T08:30:00', NULL);

INSERT INTO Ticket_SLA (ticket_id, target_response_min, target_resolution_min, first_response_at, resolved_at, breached) VALUES
(1, 60,   480,  '2026-12-20T09:30:00', NULL,                  1),
(2, 60,   240,  '2026-12-21T10:15:00', '2026-12-21T11:45:00', 0),
(3, 2880, 5760, NULL,                  NULL,                  0);

INSERT INTO Ticket_Assignment (ticket_id, technician_id, assigned_by, assigned_at, responsibility, status) VALUES
(1, 3, 1, '2026-12-20T09:10:00', 'Hardware repair',   'ACTIVE'),
(2, 2, 1, '2026-12-21T10:05:00', 'Network diagnosis', 'COMPLETED');

INSERT INTO Ticket_Comment (ticket_id, user_id, content, is_internal, created_at) VALUES
(1, 3, 'Checking the charger and battery.', 0, '2026-12-20T09:30:00'),
(1, 3, 'May need a new battery.',           1, '2026-12-20T11:00:00'),
(2, 2, 'Router restarted. Issue fixed.',    0, '2026-12-21T11:45:00');





---------------------------

-- SELECT open low-priority tickets with requester and team names.
SELECT
    t.ticket_number,
    t.description,
    t.created_at,
    u.first_name + ' ' + u.last_name AS requester_name,
    tm.team_name
FROM Ticket AS t
JOIN [User] AS u
    ON u.user_id = t.requester_id
LEFT JOIN Team AS tm
    ON tm.team_id = t.team_id
WHERE t.status = 'OPEN' AND t.priority = 'LOW'
ORDER BY t.created_at;


-- SELECT ticket_id and comment count for each ticket with comments.
SELECT ticket_id, COUNT(*) AS comment_count
FROM Ticket_Comment
GROUP BY ticket_id
ORDER BY ticket_id;

-- SELECT assets with no tickets using LEFT JOIN.
SELECT
    a.asset_id,
    a.asset_tag,
    a.asset_type,
    a.model,
    a.status
FROM Asset AS a
LEFT JOIN Ticket AS t
    ON t.asset_id = a.asset_id
WHERE t.ticket_id IS NULL
ORDER BY a.asset_id;



-- SELECT technicians and their assigned ticket counts.
SELECT
    u.user_id,
    u.first_name + ' ' + u.last_name AS technician_name,
    COUNT(ta.ticket_id) AS ticket_count
FROM [User] AS u
JOIN Role AS r
    ON r.role_id = u.role_id
LEFT JOIN Ticket_Assignment AS ta
    ON ta.technician_id = u.user_id
WHERE r.role_name = 'Technician'
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY ticket_count DESC, technician_name;



-- update status of a ticket
UPDATE Ticket
SET status = 'RESOLVED'
WHERE ticket_number = 'TCK-001';

UPDATE s
SET resolved_at = SYSDATETIME()
FROM Ticket_SLA AS s
JOIN Ticket AS t
    ON t.ticket_id = s.ticket_id
WHERE t.ticket_number = 'TCK-001';


-- delete a ticket comment, then entire ticket
DELETE FROM Ticket_Comment
WHERE comment_id = 2;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @ticket_id INT = (SELECT ticket_id FROM Ticket WHERE ticket_number = 'TCK-001');

DELETE FROM Ticket_Comment    WHERE ticket_id = @ticket_id;
DELETE FROM Ticket_Assignment WHERE ticket_id = @ticket_id;
DELETE FROM Ticket_SLA        WHERE ticket_id = @ticket_id;
DELETE FROM Ticket            WHERE ticket_id = @ticket_id;

COMMIT TRANSACTION;


-- Transaction: insert ticket + SLA + assignment, rollback a duplicate assignment.
SET XACT_ABORT OFF;  -- needed to roll back to a savepoint after an error

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Ticket (ticket_number, requester_id, team_id, description, priority)
    VALUES ('TCK-004', 4, 1, 'Cannot connect to VPN', 'HIGH');

    DECLARE @ticket_id_t INT = SCOPE_IDENTITY();

    INSERT INTO Ticket_SLA (ticket_id, target_response_min, target_resolution_min)
    VALUES (@ticket_id_t, 60, 480);

    INSERT INTO Ticket_Assignment (ticket_id, technician_id, assigned_by)
    VALUES (@ticket_id_t, 2, 1);

    SAVE TRANSACTION BeforeDuplicate;

    BEGIN TRY
        -- Same ticket and technician: violates UQ_Ticket_Technician
        INSERT INTO Ticket_Assignment (ticket_id, technician_id, assigned_by)
        VALUES (@ticket_id_t, 2, 1);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() IN (2601, 2627) AND XACT_STATE() = 1
        BEGIN
            ROLLBACK TRANSACTION BeforeDuplicate;
            PRINT 'Duplicate assignment rolled back.';
        END
        ELSE
            THROW;
    END CATCH;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;