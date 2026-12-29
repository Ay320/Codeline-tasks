USE DocMangDB;


-- Return all columns of every user.
SELECT * FROM [User];


-- Return folder names with the alias folder_name, sorted A to Z.
SELECT folder_name 
FROM FOLDER
ORDER BY folder_name;


-- Return root folders (parent is NULL).
SELECT *
FROM FOLDER
WHERE parent_folder_id IS NULL;


-- Return folders that belong to department 2.
SELECT *
FROM FOLDER
WHERE department_id =2;

-- Return documents created by user 2, sorted by title.
SELECT *
FROM DOCUMENT
WHERE created_by = 2
ORDER BY title;


-- Return documents whose current_version_no is greater than 1.
SELECT *
FROM DOCUMENT
WHERE current_version_no > 1;


--  Return documents whose title starts with L.
SELECT *
FROM DOCUMENT
WHERE title LIKE 'l%';

-- Return documents whose title contains the letter o.
SELECT *
FROM DOCUMENT
WHERE title LIKE '%o%';


-- Return users whose name ends with n.
SELECT * FROM [User]
WHERE first_name LIKE '%n';


-- Return shares with edit permission, sorted by document.
SELECT * FROM Document_Share
WHERE permission_level = 'EDIT'
ORDER BY document_id;


-- Return the TOP 2 documents by current_version_no, highest first.
SELECT TOP 2 * 
FROM DOCUMENT
ORDER BY current_version_no DESC;


-- Return the TOP 1 version of document 2 by version number, highest first.
SELECT TOP 1 *
FROM DOCUMENT
WHERE document_id = 2
ORDER BY current_version_no DESC;

