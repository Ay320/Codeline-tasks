USE DocMangDB;


INSERT INTO Role (role_name, description) VALUES
('Admin', 'Manages the system'),
('Manager', 'Manages a department'),
('Employee', 'Regular user');

INSERT INTO Department (department_name, location) VALUES
('IT', 'Building A'),
('HR', 'Building B'),
('Finance', 'Building B');

INSERT INTO [User] (role_id, department_id, first_name, last_name, email, password_hash) VALUES
(1, 1, 'Sara',  'Ali',    'sara@example.com',  'demo_hash_1'),
(2, 2, 'Ahmed', 'Said',   'ahmed@example.com', 'demo_hash_2'),
(3, 2, 'Fatma', 'Salim',  'fatma@example.com', 'demo_hash_3'),
(3, 3, 'John',  'Smith',  'john@example.com',  'demo_hash_4');

INSERT INTO User_Group (group_name, department_id, description) VALUES
('HR Team', 2, 'HR staff'),
('Finance Team', 3, 'Finance staff');

INSERT INTO Group_Member (group_id, user_id, group_role, joined_at) VALUES
(1, 2, 'Lead',   '2025-01-10'),
(1, 3, 'Member', '2025-03-15'),
(2, 4, 'Member', '2026-02-01');

INSERT INTO Folder (department_id, parent_folder_id, created_by, folder_name, folder_path, is_public) VALUES
(2, NULL, 2, 'HR',       '/HR',          0),
(2, 1,    2, 'Policies', '/HR/Policies', 1),
(3, NULL, 4, 'Finance',  '/Finance',     0);

INSERT INTO Document (folder_id, created_by, title, description, status, current_version_no) VALUES
(2, 2, 'Leave Policy',       'Annual leave rules', 'PUBLISHED', 2),
(1, 3, 'Onboarding Checklist', NULL,               'DRAFT',     1),
(3, 4, 'Budget 2026',        'Yearly budget',      'ARCHIVED',  1);

INSERT INTO Document_Version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, change_note) VALUES
(1, 2, 1, 'leave_v1.pdf',   '/files/leave_v1.pdf',   'pdf',  120000, 'First version'),
(1, 2, 2, 'leave_v2.pdf',   '/files/leave_v2.pdf',   'pdf',  135000, 'Updated leave days'),
(2, 3, 1, 'onboarding.docx','/files/onboarding.docx','docx',  45000, NULL),
(3, 4, 1, 'budget.xlsx',    '/files/budget.xlsx',    'xlsx',  98000, NULL);

INSERT INTO Document_Share (document_id, user_id, permission_level, shared_by, expires_at) VALUES
(1, 3, 'READ',  2, NULL),
(2, 2, 'EDIT',  3, '2027-01-31T23:59:00'),
(3, 1, 'READ',  4, '2026-06-30T23:59:00');  -- already expired

INSERT INTO Document_Lock (document_id, locked_by, expires_at, reason) VALUES
(2, 3, '2027-01-05T17:00:00', 'Editing checklist');


-- SELECT folder path-like hierarchy using a self-join.
SELECT
    c.folder_id,
    c.folder_name,
    p.folder_name AS parent_folder,
    CONCAT('/', CONCAT_WS('/', g.folder_name, p.folder_name, c.folder_name)) AS hierarchy
FROM Folder AS c
LEFT JOIN Folder AS p
    ON p.folder_id = c.parent_folder_id
LEFT JOIN Folder AS g
    ON g.folder_id = p.parent_folder_id
ORDER BY hierarchy;


-- SELECT documents with folder name and version count.
SELECT
    d.document_id,
    d.title,
    f.folder_name,
    COUNT(v.version_id) AS version_count
FROM Document AS d
JOIN Folder AS f
    ON f.folder_id = d.folder_id
LEFT JOIN Document_Version AS v
    ON v.document_id = d.document_id
GROUP BY d.document_id, d.title, f.folder_name
ORDER BY d.document_id;


-- SELECT latest version for each document using a subquery.
SELECT
    d.document_id,
    d.title,
    v.version_number,
    v.file_name,
    v.created_at
FROM Document AS d
JOIN Document_Version AS v
    ON v.document_id = d.document_id
WHERE v.version_number = (
    SELECT MAX(v2.version_number)
    FROM Document_Version AS v2
    WHERE v2.document_id = d.document_id
)
ORDER BY d.document_id;

--SELECT shared documents for a specific user.
SELECT
    d.document_id,
    d.title,
    s.permission_level,
    u.first_name + ' ' + u.last_name AS shared_by_name,
    s.shared_at,
    s.expires_at
FROM Document_Share AS s
JOIN Document AS d
    ON d.document_id = s.document_id
JOIN [User] AS u
    ON u.user_id = s.shared_by
WHERE s.user_id = 3
ORDER BY s.shared_at DESC;



-- SELECT locked documents and lock owner.
SELECT
    d.document_id,
    d.title,
    u.first_name + ' ' + u.last_name AS lock_owner,
    l.locked_at,
    l.expires_at,
    l.reason
FROM Document_Lock AS l
JOIN Document AS d
    ON d.document_id = l.document_id
JOIN [User] AS u
    ON u.user_id = l.locked_by
ORDER BY l.locked_at;


-- Transaction: insert document + version + share, rollback duplicate version number.

SET XACT_ABORT OFF;  -- needed for the savepoint rollback

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Document (folder_id, created_by, title)
    VALUES (1, 3, 'Remote Work Policy');

    DECLARE @document_id INT = SCOPE_IDENTITY();

    INSERT INTO Document_Version
        (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes)
    VALUES
        (@document_id, 3, 1, 'remote_v1.pdf', '/files/remote_v1.pdf', 'pdf', 80000);

    INSERT INTO Document_Share (document_id, user_id, permission_level, shared_by)
    VALUES (@document_id, 4, 'READ', 3);

    SAVE TRANSACTION BeforeDuplicate;

    BEGIN TRY
        -- Version 1 already exists for this document
        INSERT INTO Document_Version
            (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes)
        VALUES
            (@document_id, 3, 1, 'remote_copy.pdf', '/files/remote_copy.pdf', 'pdf', 81000);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() IN (2601, 2627) AND XACT_STATE() = 1
        BEGIN
            ROLLBACK TRANSACTION BeforeDuplicate;
            PRINT 'Duplicate version rolled back.';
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

SELECT d.document_id, d.title, v.version_number, v.file_name
FROM Document AS d
JOIN Document_Version AS v
    ON v.document_id = d.document_id
WHERE d.title = 'Remote Work Policy';