USE DocMangDB;


-- Return document title and folder name for every document using INNER JOIN on DOCUMENT.folder_id = FOLDER.folder_id.
SELECT D.title, F.folder_name
FROM document D JOIN folder F ON D.folder_id = F.folder_id;


-- Return document title, folder name, and department name by joining DOCUMENT, FOLDER, and DEPARTMENT.
SELECT D.title, F.folder_name, DP.department_name
FROM document D JOIN folder F ON D.folder_id = F.folder_id
JOIN Department DP ON DP.department_id = F.department_id;


-- Return every folder name with any linked document title using LEFT JOIN from FOLDER to DOCUMENT.
SELECT f.folder_name, d.title AS document_title
FROM Folder AS f
LEFT JOIN Document AS d
ON d.folder_id = f.folder_id;


-- Return every folder that has no linked document using LEFT JOIN and IS NULL.
SELECT f.folder_id, f.folder_name
FROM Folder AS f
LEFT JOIN Document AS d
ON d.folder_id = f.folder_id
WHERE d.document_id IS NULL;


-- Return every user email with any share permission they received, using DOCUMENT_SHARE RIGHT JOIN USER.
SELECT u.email, s.permission_level
FROM Document_Share AS s
RIGHT JOIN [User] AS u
ON u.user_id = s.user_id;


-- Return all folders and all documents with FULL OUTER JOIN on the folder key.
SELECT f.folder_id, f.folder_name, d.document_id, d.title AS document_title
FROM Folder AS f
FULL OUTER JOIN Document AS d
ON d.folder_id = f.folder_id;


-- Return every role and department combination with ROLE CROSS JOIN DEPARTMENT.
SELECT r.role_name, d.department_name
FROM Role AS r
CROSS JOIN Department AS d;



-- SELF: return child folder name and parent folder name with a self-join on FOLDER.parent_folder_id.
SELECT c.folder_name AS child_folder, p.folder_name AS parent_folder
FROM Folder c
JOIN Folder p
ON p.folder_id = c.parent_folder_id;


-- M:N: return group name, member email, and group role via GROUP_MEMBER, USER_GROUP, and USER.
SELECT g.group_name, u.email AS member_email, gm.group_role
FROM Group_Member AS gm
JOIN User_Group AS g
ON g.group_id = gm.group_id
JOIN [User] AS u
ON u.user_id = gm.user_id;


-- Return document title, version number, uploader email, and uploader department via DOCUMENT_VERSION, DOCUMENT, USER, and DEPARTMENT.
SELECT d.title AS document_title, v.version_number, u.email AS uploader_email, dp.department_name AS uploader_department
FROM Document_Version AS v
JOIN Document AS d
ON d.document_id = v.document_id
JOIN [User] AS u
ON u.user_id = v.uploaded_by
JOIN Department AS dp
ON dp.department_id = u.department_id;


-- Return every document with share recipient email and lock holder email using LEFT JOINs and two USER aliases.
SELECT d.document_id, d.title, ru.email AS share_recipient_email, lu.email AS lock_holder_email
FROM Document AS d
LEFT JOIN Document_Share AS s
ON s.document_id = d.document_id
LEFT JOIN [User] AS ru
ON ru.user_id = s.user_id
LEFT JOIN Document_Lock AS l
ON l.document_id = d.document_id
LEFT JOIN [User] AS lu
ON lu.user_id = l.locked_by;


-- Return every document with its active share recipient and permission by filtering is_active = TRUE in the LEFT JOIN ON clause.
SELECT d.document_id, d.title, u.email AS share_recipient_email, s.permission_level
FROM Document AS d
LEFT JOIN Document_Share AS s
ON s.document_id = d.document_id  AND s.is_active = 1
LEFT JOIN [User] AS u
ON u.user_id = s.user_id;