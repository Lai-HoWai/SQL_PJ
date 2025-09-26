DROP TABLE IF EXISTS EMPLOYEE;
DROP TABLE IF EXISTS DEPARTMENT;
CREATE TABLE EMPLOYEE
		(Fname		VARCHAR(15)		NOT NULL,
		/* VARCHAR(N) character string with varying length, with N maximum number of character */
		/* Null is not permitted in this attribute*/
		/* If shorter string is entered, then it paddled with 5 blanks, ignored when compare */
		Minit		CHAR,
		Lname		VARCHAR(15)		NOT NULL,
		Ssn			CHAR(9)			NOT NULL,
		Bdate		DATE,
		Address		VARCHAR(30),
		Sex			CHAR,
		Salary		DECIMAL(10,2),
		/* Formatted numbers can be declared by using DECIMAL(i,j) , where i is precision, the total num of deciaml digits and j is the number of the digits after decimal pt. */
		Super_ssn	CHAR(9),
		Dno			INT				NOT NULL,
		PRIMARY KEY (Ssn)
		);
		
CREATE TABLE DEPARTMENT
		(Dname		VARCHAR(15)		NOT NULL,
		Dnumber		INT				NOT NULL,
		Mgr_ssn		CHAR(9)			NOT NULL,
		Mgt_start_date	DATE,
		/* YYYY-MM-DD */
		PRIMARY KEY (Dnumber),
		/* Uniquely identify a tuple in the table, only 1 in 1 table */

		UNIQUE(Dname),
		/* unique key to identify tuple, candidate key */
		FOREIGN KEY(Mgr_ssn)REFERENCES EMPLOYEE(Ssn));
		/* Foreign key is a field in table that is prim key in another table. can have more than 1 foreign in 1 table*/

CREATE TABLE DEPT_LOCATIONS
	(Dnumber		INT				NOT NULL,
	Dlocation		VARCHAR(15)		NOT NULL,
	PRIMARY KEY (Dnumber, Dlocation),
	FOREIGN KEY (Dnumber) REFERENCES DEPARTMENT(Dnumber)
	);
