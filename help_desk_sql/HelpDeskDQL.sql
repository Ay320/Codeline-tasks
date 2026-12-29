Use HelpDeskDB;


-- Return all columns of every ticket.
SELECT * FROM Ticket;

-- Return ticket numbers with the alias ticket_no, sorted A to Z.
SELECT ticket_number AS ticket_no
FROM Ticket
ORDER BY ticket_number;


--  Return tickets whose status is Open.
SELECT * FROM Ticket
WHERE status = 'OPEN';


-- Return open tickets with High or Critical priority.
SELECT * FROM Ticket
WHERE status = 'OPEN' AND priority IN('HIGH','CRITICAL');


--  Return tickets that have no asset.
SELECT * FROM Ticket
WHERE asset_id IS NULL;   -- cannot use =


-- Return tickets whose number starts with TCK.
SELECT * FROM Ticket
WHERE ticket_number LIKE 'TCK%'; 


--  Return assets whose tag ends with 02.
SELECT * FROM Asset
WHERE asset_tag LIKE '%02'; 


-- Return users whose name contains the letter a.
SELECT * FROM [User]
WHERE first_name LIKE '%a%';


-- Return active assets that are not assigned.
SELECT * FROM Asset
WHERE status != 'ASSIGNED'; 


-- Return breached SLA rows with response and resolution targets.
SELECT * FROM Ticket_SLA
WHERE breached = 1; 


-- Return the TOP 2 tickets by ticket id, newest (highest) first.
SELECT TOP 2 * FROM Ticket
ORDER BY ticket_number;  -- return highest then sort



-- Return the TOP 1 SLA row by response target, lowest first, ignoring NULL targets.
SELECT TOP 1 * FROM Ticket_SLA
WHERE target_response_min IS NOT NULL
ORDER BY target_response_min asc;


