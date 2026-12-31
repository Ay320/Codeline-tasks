USE DocMangDB;



-- Count rows in DOCUMENT as document_count.
SELECT count(document_id)
From document;


-- Count documents with current_version_no > 0.
SELECT count(document_id)
From document
where current_version_no > 0;


-- count distinct created_by values in DOCUMENT.
SELECT DISTINCT count(created_by)
From document;


--  count documents per folder_id, ordered by count then folder id.
SELECT count(document_id) as num_of_docs, folder_id
From document
group by folder_id
order by count(folder_id), folder_id;


-- Return MIN and MAX current_version_no from DOCUMENT, plus AVG(version_number) from DOCUMENT_VERSION
select min(current_version_no) as current_version_no, max(current_version_no) as current_version_no, AVG(version_number) as version_number
from document d join Document_Version v
on v.document_id = d.document_id;


-- Return document ids whose average version number is greater than 1 using HAVING.
select d.document_id, AVG(version_number) as version_number
from document d join Document_Version v
on v.document_id = d.document_id
group by d.document_id
having AVG(version_number) >1;


-- Count versions per document where version_number >= 2, placed in WHERE.
select count(version_number), d.document_id
from document d join Document_Version v
on v.document_id = d.document_id
where version_number >1
group by d.document_id;


-- Return documents with more than one version using HAVING.
select count(version_number) as version_count, d.document_id
from document d join Document_Version v
on v.document_id = d.document_id
group by d.document_id
having count(version_number) >1;


-- return folder id and document_count, ordered by the alias descending then folder id.
select count(d.document_id) as doc_count, d.folder_id
from document d 
group by d.folder_id
order by doc_count desc, folder_id desc;

--select * from document;


-- return the top two folders by document count with ORDER BY, LIMIT/TOP, and a tie-break.
select TOP 2 count(d.document_id) as doc_count, d.folder_id
from document d 
group by d.folder_id
order by doc_count desc, folder_id desc;


-- 
SELECT d.folder_id, COUNT(*) AS document_count 
FROM DOCUMENT d 
GROUP BY d.folder_id
having COUNT(*) >0;