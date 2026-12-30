USE HelpDeskDB;

SELECT * FROM TICKET;


-- Return ticket number and team name via TICKET.team_id = TEAM.team_id.
SELECT t.ticket_number, s.team_name
FROM Ticket t, Team s
WHERE t.team_id = s.team_id;


-- Return ticket number, team name, and department name via TICKET, TEAM, and DEPARTMENT.
SELECT t.ticket_number, s.team_name, d.department_name
FROM Ticket t INNER JOIN  Team s 
ON t.team_id = s.team_id
INNER JOIN Department d ON d.department_id = s.department_id;


-- Return every team with any linked ticket number using LEFT JOIN from TEAM.
SELECT s.team_name, t.ticket_number
FROM Team s LEFT JOIN Ticket t
ON t.team_id = s.team_id;


-- Return every team that has no linked ticket using LEFT JOIN and IS NULL.
SELECT s.team_name, t.ticket_number
FROM Team s LEFT JOIN Ticket t
ON t.team_id = s.team_id
WHERE t.ticket_number IS NULL;


-- Return every user email with any technician assignment using TICKET_ASSIGNMENT RIGHT JOIN USER on technician_id.
SELECT U.email, TA.*
FROM TICKET_ASSIGNMENT AS TA
RIGHT JOIN [USER] AS U
ON TA.technician_id = U.user_id;


-- Return all teams and all tickets with FULL OUTER JOIN on the team key.
SELECT s.team_name, t.ticket_number
FROM Team s FULL OUTER JOIN Ticket t
ON t.team_id = s.team_id;



-- Return every team and role combination with TEAM CROSS JOIN ROLE.
SELECT s.team_name, r.role_name
FROM Team s CROSS JOIN Role r;


-- SELF: pair users who share a role_id using two USER aliases and u1.user_id <u2.user_id.
SELECT u1.user_id AS User1, u2.user_id AS User2, u1.role_id
FROM [USER] AS u1
INNER JOIN [USER] AS u2
ON u1.role_id = u2.role_id AND u1.user_id < u2.user_id;


-- M:N: return team name, member email, and team role via TEAM_MEMBER, TEAM, and USER.
SELECT s.team_name, m.team_role, u.email
FROM Team s JOIN Team_member m
ON s.team_id = m.team_id
JOIN [User] u ON u.user_id = m.user_id;


-- Return ticket number, team name, technician email, and assignment role via TICKET, TEAM, TICKET_ASSIGNMENT, and USER.
SELECT T.ticket_number, TM.team_name, U.email AS technician_email, TA.responsibility
FROM TICKET AS T
INNER JOIN TEAM AS TM
ON T.team_id = TM.team_id
INNER JOIN TICKET_ASSIGNMENT AS TA
ON T.ticket_id = TA.ticket_id
INNER JOIN [USER] AS U
ON TA.technician_id = U.user_id;


-- Return every ticket with asset tag and SLA breached flag using LEFT JOINs to ASSET and TICKET_SLA.
SELECT T.ticket_number, A.asset_tag, TS.breached
FROM TICKET AS T
LEFT JOIN ASSET AS A
ON T.asset_id = A.asset_id
LEFT JOIN TICKET_SLA AS TS
ON T.ticket_id = TS.ticket_id;


-- Return every ticket with its internal comments and author email by filtering is_internal = TRUE in the LEFT JOIN ON clause.
SELECT T.ticket_number,t.requester_id, U.email, TC.*
FROM TICKET AS T
LEFT JOIN [User] AS U
ON T.requester_id = U.user_id
LEFT JOIN Ticket_Comment AS TC
ON TC.ticket_id = T.ticket_id
WheRE TC.is_internal = 1;

