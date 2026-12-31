Use HelpDeskDB;


-- Count rows in TICKET as ticket_count.
SELECT COUNT(*) AS ticket_count
FROM Ticket;


-- Count tickets with status = 'Open'.
SELECT COUNT(*) AS open_ticket_count
FROM Ticket
WHERE status = 'OPEN';


-- Count distinct requester_id values in TICKET.
SELECT COUNT(DISTINCT requester_id) AS distinct_requester_count
FROM Ticket;


-- Count tickets per team_id, ordered by count then team id
SELECT team_id, COUNT(*) AS ticket_count
FROM Ticket
GROUP BY team_id
ORDER BY ticket_count, team_id;


-- return MIN and MAX target_response_min from TICKET_SLA using only the values shown in the snapshot.
SELECT MIN(target_response_min) AS min_target_response_min, MAX(target_response_min) AS max_target_response_min
FROM Ticket_SLA;


-- return ticket ids with more than one technician assignment using HAVING.
SELECT ticket_id, COUNT(*) AS assignment_count
FROM Ticket_Assignment
GROUP BY ticket_id
HAVING COUNT(*) > 1;


-- Count tickets per team where priority IN ('High', 'Critical'), placed in WHERE.
SELECT team_id, COUNT(*) AS high_critical_ticket_count
FROM Ticket
WHERE priority IN ('HIGH', 'CRITICAL')
GROUP BY team_id;


-- Return teams with more than one ticket using HAVING.
SELECT team_id, COUNT(*) AS ticket_count
FROM Ticket
GROUP BY team_id
HAVING COUNT(*) > 1;


-- return team id and ticket_count, ordered by the alias descending then team id.
SELECT team_id, COUNT(*) AS ticket_count
FROM Ticket
GROUP BY team_id
ORDER BY ticket_count DESC, team_id;


-- compare TEAM LEFT JOIN TICKET with status = 'Open' in WHERE versus in ON.
SELECT t.team_id, t.team_name, COUNT(k.ticket_id) AS open_ticket_count
FROM Team AS t
LEFT JOIN Ticket AS k
ON k.team_id = t.team_id
WHERE k.status = 'OPEN'
GROUP BY t.team_id, t.team_name;



-- return the top two teams by ticket count with ORDER BY, LIMIT/TOP, and a tie-break.
SELECT TOP 2 team_id, COUNT(*) AS ticket_count
FROM Ticket
GROUP BY team_id
ORDER BY ticket_count DESC, team_id;


-- 
SELECT t.team_id, COUNT(*) AS ticket_count 
FROM TICKET t 
GROUP BY t.team_id
having COUNT(*) >1;

