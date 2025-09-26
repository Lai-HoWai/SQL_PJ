--- SQL Library 2
SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM issued_status;
SELECT * FROM members;
SELECT * FROM return_status;

---task 13: Identify Members with Overdue Book :Write a query to identify members who have overdue books (assume a 30-day return period). Display the member's_id, member's name, book title, issue date, and days overdue.
--incorrect interpretation of meaning but usage of datediff
SELECT member_id, member_name,ist.issued_book_name, ist.issued_date,DATEDIFF(DAY,ist.issued_date,r.return_date) as over_dues_days
FROM members AS m, issued_status AS ist, return_status as r
WHERE m.member_id = ist.issued_member_id AND ist.issued_id = r.issued_id AND DATEDIFF(DAY,ist.issued_date,r.return_date)>30;
---------------------------------------------------------------------------------------------------------------------------------------
SELECT ist.issued_member_id,m.member_name, bk.book_title, ist.issued_date,DATEDIFF(DAY,ist.issued_date , GETDATE()) as over_dues_days
FROM issued_status as ist
JOIN
members as m ON m.member_id = ist.issued_member_id
JOIN
books AS bk
on bk.isbn = ist.issued_book_isbn
LEFT JOIN
return_status as r
ON r.issued_id = ist.issued_id
WHERE r.return_date IS NULL
		AND
		DATEDIFF(DAY,ist.issued_date , GETDATE()) >30
ORDER BY ist.issued_member_id;
-- should add condition where return - ist is >30

---------------------------------------------
---Task 14: Update Book Status on Return ,Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).
---chage 1 mannually
--return only contain 1-13
---130 is not returned
SELECT * from issued_status
WHERE issued_book_isbn = '978-0-451-52994-2';

SELECT * FROM return_status
WHERE issued_id='IS130';

--NOT RETURNED
UPDATE books
SET status = 'no'
WHERE isbn = '978-0-451-52994-2';
--- status to no

------------------------------if return insert and update
INSERT INTO return_status (return_id, issued_id, return_date,book_quality)
VALUES
('RS125','IS130', GETDATE(),'Good');
SELECT * FROM return_status
WHERE issued_id = 'IS130';

UPDATE books
SET status = 'no'
WHERE isbn = '978-0-451-52994-2';


-----store procedures, as soon as someone enter the return, update
----when someone add reord will use this, when return book basically is insert into return table, add p_ as it is entered by user
	/*
CREATE OR REPLACE PROCEDURE book add_return_records(p_return_id	VARCHAR(10),p_issued_id	VARCHAR(10),p_book_quality	VARCHAR(15))
LANGUAGE plgsql
AS $$

DECLARE
	v_isbn	VARCHAR(50);
	v_book_name	VARCHAR(50);
BEGIN 
	--LOGIC AND CODE
	--insert into return table when return
	INSERT INTO return_status (return_id, issued_id, return_date, book_quality)
	VALUES
	(p_return_id,p_issued_id, GETDATE(),p_book_quality);
	-------then after return record, also update book

	UPDATE books
	SET status = 'yes'
	WHERE isbn = ;
	*/
	--oh no we dont have isbn
	/*
	SELECT
		issued_book_isbn
		book_title
		INTO
		v_isbn,
		v_book_name
	FROM issued_status
	WHERE issued_id = p_issued_id;

	UPDATE books
	SET status = 'yes'
	WHERE isbn =v_isbn ;
	
	RAISE NOTICE 'UPDATED %', v_book_name;
END;
$$

CALL add_return_record()
*/
---------------------------------------------------------------------------------
CREATE PROCEDURE add_return_records  --CREATE PROCEDURE (PROCE-NAME)
	@p_return_id	VARCHAR(10),			--@p_varname vartype,
	@p_issued_id	VARCHAR(10),
	@p_book_quality	VARCHAR(15)
AS									--AS
BEGIN								-- BEGIN
	SET NOCOUNT ON;---suppress server x rows affected messgaes.
	DECLARE @v_isbn		VARCHAR(50);
	DECLARE	@v_book_name	VARCHAR(50);

	--inseert
	INSERT INTO return_status (return_id, issued_id, return_date, book_quality)
	VALUES
	(@p_return_id,@p_issued_id, GETDATE(),@p_book_quality);

	SELECT
		@v_isbn=issued_book_isbn,
		@v_book_name=issued_book_name
	FROM issued_status
	WHERE issued_id = @p_issued_id;
	UPDATE books
	SET status = 'yes'
	WHERE isbn =@v_isbn ;

	PRINT 'UPDATED ' + @v_book_name;
END;

SELECT * FROM issued_status
WHERE issued_id = 'IS135'

SELECT * FROM return_status
WHERE issued_id = 'IS135';

----------------not returned
--issued = IS135
--isbn = WHERE isbn = '978-0-307-58837-1'
---test IS135


SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

EXEC add_return_records 'RS130','IS135','Good';

-------Task 15: Branch Performance Report Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.
SELECT b.branch_id,SUM(bk.rental_price) AS branch_rent
FROM branch as b, issued_status as ist, books as bk, employees as e
WHERE b.branch_id = e.branch_id AND e.emp_id = ist.issued_emp_id AND ist.issued_book_name = bk.book_title
GROUP BY b.branch_id;
---------------------------------------------------------------------------------------------------------------

SELECT b.branch_id,b.manager_id,COUNT(ist.issued_id) as number_of_books, COUNT(r.return_id)as number_of_book_return,SUM(bk.rental_price) as total_revenue
INTO branch_reports
FROM branch as b
JOIN employees as e
ON b.branch_id = e.branch_id
JOIN issued_status as ist
ON ist.issued_emp_id = e.emp_id
LEFT JOIN return_status as r
ON r.issued_id = ist.issued_id
JOIN books as bk
ON ist.issued_book_isbn = bk.isbn
GROUP BY b.branch_id,b.manager_id;

SELECT * FROM branch_reports;






----Task 16: Create a Table of Active Members Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.
DROP TABLE IF EXISTs active_members;

SELECT m.member_id, COUNT(*) AS ist_num
INTO active_members
FROM members AS m, issued_status AS ist
WHERE m.member_id = ist.issued_member_id
GROUP BY m.member_id;

select* from active_members;

---Task 17: Find Employees with the Most Book Issues Processed,Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch
SELECT Top 3 emp_id,emp_name,b.branch_id,manager_id,b.branch_address ,COUNT(*) as num_books
FROM employees as e, issued_status as ist, branch AS b
WHERE e.emp_id=ist.issued_emp_id AND e.branch_id = b.branch_id
GROUP BY emp_id,emp_name,b.branch_id,manager_id,b.branch_address
ORDER BY COUNT(*) DESC;
-----Task 18: Identify Members Issuing High-Risk Books Write a query to identify members who have issued books more than twice with the status "damaged" in the books table. Display the member name, book title, and the number of times they've issued damaged books.
-----Task 19: Stored Procedure Objective: Create a stored procedure to manage the status of books in a library system. Description: Write a stored procedure that updates the status of a book in the library based on its issuance. The procedure should function as follows: The stored procedure should take the book_id as an input parameter. The procedure should first check if the book is available (status = 'yes'). If the book is available, it should be issued, and the status in the books table should be updated to 'no'. If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.
--
SELECT ist.issued_member_id,COUNT(*)
FROM members as m, issued_status as ist, return_status as r
WHERE ist.issued_id = r.issued_id and book_quality = 'Damaged'
GROUP BY ist.issued_member_id;

SELECT * FROM return_status;
---The stored procedure should take the book_id as an input parameter. 
--The procedure should first check if the book is available (status = 'yes'). 
--If the book is available, it should be issued, and the status in the books table should be updated to 'no'.
--If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.

CREATE PROCEDURE issue_book
	@p_issued_id	VARCHAR(10),
	@p_issued_member_id	VARCHAR(30),
	@p_issued_book_isbn	VARCHAR(30),
	@p_issued_emp_id	VARCHAR(10)
AS
BEGIN
	DECLARE @v_status	VARCHAR(10);

	SELECT @v_status = status
	FROM books
	WHERE isbn = @p_issued_book_isbn;

	IF @v_status = 'yes'
	BEGIN
		INSERT INTO issued_status(issued_id,issued_member_id,issued_date,issued_book_isbn,issued_emp_id)
		VALUES	(@p_issued_id,@p_issued_member_id, GETDATE(), @p_issued_book_isbn,@p_issued_emp_id);

		UPDATE books
		SET status = 'no'
		Where isbn = @p_issued_book_isbn;
		PRINT 'Book records added successfully for book isbn :'+ @p_issued_book_isbn;
	END
	ELSE
	BEGIN
		PRINT'Sorry to inform you the book you have requested is unavailable book_isbn:'+@p_issued_book_isbn;
	END;

END;
--Task 20: Create Table As Select (CTAS) Objective: Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.

--Description: Write a CTAS query to create a new table that lists each member and the books they have issued but not returned within 30 days. 
--The table should include: The number of overdue books. The total fines, with each day's fine calculated at $0.50. The number of books issued by each member. 
--The resulting table should show: Member ID Number of overdue books Total fines
SELECT * FROM issued_status;
SELECT * FROM return_status;


SELECT ist.issued_member_id,ist.issued_id,r.issued_id,ISNULL(r.return_date,CAST(GETDATE() AS DATE)) as return_date,
	DATEDIFF(day,ist.issued_date,ISNULL(r.return_date,CAST(GETDATE() AS DATE))) AS day_lagged,
	CASE
		WHEN DATEDIFF(day,ist.issued_date,ISNULL(r.return_date,CAST(GETDATE() AS DATE))) <30
		THEN 0
		ELSE DATEDIFF(day,ist.issued_date,ISNULL(r.return_date,CAST(GETDATE() AS DATE)))*0.5
	END as fee
FROM issued_status as ist
LEFT JOIN return_status as r
ON ist.issued_id = r.issued_id;
