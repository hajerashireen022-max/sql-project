/* ============================================================================
   SQL SERVER PROJECT  -  STUDENT COURSE MANAGEMENT (SchoolDB)
   ----------------------------------------------------------------------------
   Tool     : SQL Server Management Studio (SSMS)      Version : SQL Server 2017 or later
   Tables   : Students, Courses, Enrollments (3 small tables)
  
     Part 1  Create database and tables (PRIMARY KEY, FOREIGN KEY, CHECK, DEFAULT, UNIQUE)
     Part 2  Insert sample data
     Part 3  SELECT, WHERE, ORDER BY, TOP, LIKE, IN, BETWEEN, NULL
     Part 4  Functions (text, date, number) and CASE
     Part 5  GROUP BY, HAVING, aggregate functions
     Part 6  JOINS (INNER, LEFT) and subqueries
     Part 7  INSERT, UPDATE, DELETE (safely, with transactions)
     Part 8  View, Stored procedure, Index
     Part 9  Practice questions with answers
   ============================================================================ */


/* ============================================================================
   PART 1 - CREATE DATABASE AND TABLES
   ============================================================================ */

USE master;


-- If SchoolDB already exists, remove it so the script can be re-run.
IF DB_ID('SchoolDB') IS NOT NULL
BEGIN
    ALTER DATABASE SchoolDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;  -- disconnect other users
    DROP DATABASE SchoolDB;
END


CREATE DATABASE SchoolDB;

USE SchoolDB;


-- TABLE 1: Students  (one row per student)
CREATE TABLE dbo.Students
(
    StudentID    INT IDENTITY(1,1) PRIMARY KEY,          -- auto number 1,2,3...  unique id
    FirstName    NVARCHAR(50)  NOT NULL,                 -- NOT NULL = must have a value
    LastName     NVARCHAR(50)  NOT NULL,
    Email        NVARCHAR(100) NOT NULL UNIQUE,          -- UNIQUE = no two students share an email
    City         NVARCHAR(50)  NULL,                     -- NULL allowed = value may be unknown
    DateOfBirth  DATE          NULL,
    JoinedOn     DATE          NOT NULL DEFAULT (CAST(GETDATE() AS DATE))  -- default = today
);

-- TABLE 2: Courses  (one row per course)
CREATE TABLE dbo.Courses
(
    CourseID     INT IDENTITY(1,1) PRIMARY KEY,
    CourseName   NVARCHAR(100) NOT NULL UNIQUE,
    Fee          DECIMAL(10,2) NOT NULL CHECK (Fee >= 0),   -- CHECK = rule: fee cannot be negative
    DurationDays INT           NOT NULL CHECK (DurationDays > 0)
);

-- TABLE 3: Enrollments  (which student joined which course - links the two tables)
CREATE TABLE dbo.Enrollments
(
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID    INT  NOT NULL FOREIGN KEY REFERENCES dbo.Students(StudentID),  -- must exist in Students
    CourseID     INT  NOT NULL FOREIGN KEY REFERENCES dbo.Courses(CourseID),    -- must exist in Courses
    EnrollDate   DATE NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
    Marks        INT  NULL CHECK (Marks BETWEEN 0 AND 100),                     -- NULL = exam not taken yet
    CONSTRAINT UQ_Student_Course UNIQUE (StudentID, CourseID)   -- a student cannot join the same course twice
);


-- RELATIONSHIP:  Students 1 ----- * Enrollments * ----- 1 Courses
-- (one student can take many courses, one course has many students)


/* ============================================================================
   PART 2 - INSERT SAMPLE DATA
   ============================================================================ */

INSERT INTO dbo.Students (FirstName, LastName, Email, City, DateOfBirth, JoinedOn) VALUES
 (N'Aarav', N'Sharma', N'aarav@mail.com', N'Mumbai',    '2002-05-14', '2026-01-05'),  -- ID 1
 (N'Diya',  N'Patel',  N'diya@mail.com',  N'Ahmedabad', '2003-01-22', '2026-01-05'),  -- ID 2
 (N'Rohan', N'Gupta',  N'rohan@mail.com', N'Delhi',     '2001-11-09', '2026-01-12'),  -- ID 3
 (N'Sneha', N'Reddy',  N'sneha@mail.com', N'Hyderabad', '2002-07-30', '2026-01-12'),  -- ID 4
 (N'Kabir', N'Singh',  N'kabir@mail.com', N'Delhi',     '2003-03-18', '2026-02-01'),  -- ID 5
 (N'Meera', N'Iyer',   N'meera@mail.com', N'Chennai',   '2002-09-05', '2026-02-01'),  -- ID 6
 (N'Arjun', N'Nair',   N'arjun@mail.com', N'Mumbai',    '2001-12-25', '2026-02-15'),  -- ID 7
 (N'Isha',  N'Verma',  N'isha@mail.com',  N'Delhi',     '2003-06-11', '2026-03-01');  -- ID 8 (no course yet)

 SELECT * FROM dbo.Students;

INSERT INTO dbo.Courses (CourseName, Fee, DurationDays) VALUES
 (N'SQL Basics', 3000, 30),   -- ID 1
 (N'Python',     4000, 45),   -- ID 2
 (N'Web Design', 3500, 40),   -- ID 3
 (N'Excel',      2000, 20);   -- ID 4

  SELECT * FROM dbo.Courses;

INSERT INTO dbo.Enrollments (StudentID, CourseID, EnrollDate, Marks) VALUES
 (1, 1, '2026-01-10', 85),
 (1, 2, '2026-02-01', 78),
 (2, 1, '2026-01-10', 92),
 (3, 1, '2026-01-15', 67),
 (3, 3, '2026-02-10', 74),
 (4, 2, '2026-01-20', 88),
 (4, 4, '2026-03-05', NULL),   -- exam not taken yet
 (5, 1, '2026-02-05', 55),
 (6, 3, '2026-02-12', 81),
 (7, 2, '2026-03-01', NULL),   -- exam not taken yet
 (7, 1, '2026-03-02', 70);

  SELECT * FROM dbo.Enrollments;

-- CHECK: the tables should have 8, 4 and 11 rows.
SELECT (SELECT COUNT(*) FROM dbo.Students)    AS Students,      -- expected 8
       (SELECT COUNT(*) FROM dbo.Courses)     AS Courses,       -- expected 4
       (SELECT COUNT(*) FROM dbo.Enrollments) AS Enrollments;   -- expected 11



/* ============================================================================
   PART 3 - READING DATA WITH SELECT
   ============================================================================ */

-- 3.1 All columns, all rows  (fine for learning; avoid SELECT * in real projects)
SELECT * FROM dbo.Students;

-- 3.2 Only the columns you need + a nicer column name (alias)
SELECT FirstName, LastName, City AS Town FROM dbo.Students;

-- 3.3 WHERE filters rows
SELECT FirstName, City FROM dbo.Students WHERE City = N'Delhi';          -- 3 rows: Rohan, Kabir, Isha

-- 3.4 AND / OR / NOT
SELECT FirstName, City FROM dbo.Students WHERE City = N'Delhi' AND DateOfBirth >= '2003-01-01';  -- 2 rows: Kabir, Isha
SELECT FirstName, City FROM dbo.Students WHERE City = N'Mumbai' OR City = N'Chennai';          -- 3 rows

-- 3.5 IN = shorter OR     BETWEEN = range (both ends included)
SELECT FirstName, City FROM dbo.Students WHERE City IN (N'Mumbai', N'Chennai');                 -- same 3 rows
SELECT EnrollmentID, Marks FROM dbo.Enrollments WHERE Marks BETWEEN 70 AND 85;                  -- 4 rows: 85,78,74,70

-- 3.6 LIKE = pattern search     % = any number of characters, _ = exactly one
SELECT FirstName FROM dbo.Students WHERE FirstName LIKE N'A%';       -- starts with A: Aarav, Arjun
SELECT FirstName FROM dbo.Students WHERE Email LIKE N'%a@mail.com';  -- email ends with "a@mail.com": 4 rows (Diya, Sneha, Meera, Isha)
SELECT FirstName FROM dbo.Students WHERE FirstName LIKE N'_iya';     -- exactly 4 letters, ends with "iya": Diya

-- 3.7 NULL means "unknown". Never write  Marks = NULL.  Use IS NULL / IS NOT NULL.
SELECT EnrollmentID, StudentID, Marks FROM dbo.Enrollments WHERE Marks IS NULL;       -- 2 rows
SELECT EnrollmentID, StudentID, Marks FROM dbo.Enrollments WHERE Marks IS NOT NULL;   -- 9 rows

-- 3.8 ORDER BY sorts. ASC = smallest first (default), DESC = biggest first
SELECT FirstName, DateOfBirth FROM dbo.Students ORDER BY DateOfBirth DESC;    -- youngest first (Isha)
SELECT FirstName, City FROM dbo.Students ORDER BY City, FirstName;            -- by city, then by name

-- 3.9 TOP = only the first N rows (use with ORDER BY!)
SELECT TOP (3) EnrollmentID, StudentID, Marks FROM dbo.Enrollments WHERE Marks IS NOT NULL ORDER BY Marks DESC;  -- 92, 88, 85

-- 3.10 DISTINCT = remove duplicates
SELECT DISTINCT City FROM dbo.Students ORDER BY City;     -- 5 cities


/* ============================================================================
   PART 4 - FUNCTIONS AND CASE
   ============================================================================ */

-- 4.1 Text functions
SELECT FirstName + N' ' + LastName AS FullName,     -- + joins text
       UPPER(City)                  AS CityUpper,
       LEN(FirstName)               AS NameLength,
       LEFT(FirstName, 1)           AS Initial
FROM dbo.Students;

-- 4.2 Date functions
SELECT FirstName,
       DateOfBirth,
       DATEDIFF(YEAR, DateOfBirth, GETDATE())  AS ApproxAge,      -- counts year boundaries (approximate)
       YEAR(JoinedOn)                           AS JoinYear,
       DATENAME(MONTH, JoinedOn)                AS JoinMonth,
       DATEADD(DAY, 30, JoinedOn)               AS Plus30Days
FROM dbo.Students;

-- 4.3 Number functions
SELECT CourseName, Fee, ROUND(Fee * 0.10, 0) AS TenPercent, Fee * 1.18 AS FeeWithGST FROM dbo.Courses;

-- 4.4 NULL handling: ISNULL(value, replacement)
SELECT EnrollmentID, ISNULL(Marks, 0) AS MarksOrZero FROM dbo.Enrollments;

-- 4.5 CASE = IF / ELSE inside a query  -> turn marks into grades
SELECT EnrollmentID, Marks,
       CASE
            WHEN Marks IS NULL THEN 'Pending'
            WHEN Marks >= 85   THEN 'A'
            WHEN Marks >= 70   THEN 'B'
            WHEN Marks >= 60   THEN 'C'
            ELSE 'D'
       END AS Grade
FROM dbo.Enrollments;
-- EXPECTED: 85 A, 78 B, 92 A, 67 C, 74 B, 88 A, NULL Pending, 55 D, 81 B, NULL Pending, 70 B



/* ============================================================================
   PART 5 - GROUPING AND SUMMARIES
   ============================================================================ */

-- 5.1 Aggregate functions: COUNT, SUM, AVG, MIN, MAX
SELECT COUNT(*)   AS AllRows,        -- 11
       COUNT(Marks) AS RowsWithMarks, -- 9 (COUNT(column) skips NULL)
       MIN(Marks) AS Lowest,          -- 55
       MAX(Marks) AS Highest,         -- 92
       AVG(Marks) AS Average          -- 76 (integer division! see tip below)
FROM dbo.Enrollments;


-- 5.2 GROUP BY = one result row per group.  Students per city:
SELECT City, COUNT(*) AS Students FROM dbo.Students GROUP BY City ORDER BY Students DESC;
-- EXPECTED: Delhi 3, Mumbai 2, then Ahmedabad / Chennai / Hyderabad 1 each

-- 5.3 HAVING = filter AFTER grouping  (WHERE filters BEFORE grouping)
SELECT City, COUNT(*) AS Students FROM dbo.Students GROUP BY City HAVING COUNT(*) >= 2;   -- Delhi, Mumbai

-- 5.4 Average marks per course  (needs a JOIN - explained in Part 6)
SELECT c.CourseName, COUNT(*) AS Enrolled, AVG(e.Marks * 1.0) AS AvgMarks
FROM dbo.Enrollments e JOIN dbo.Courses c ON c.CourseID = e.CourseID
GROUP BY c.CourseName ORDER BY c.CourseName;
-- EXPECTED: Excel 1 NULL | Python 3 83.0 | SQL Basics 5 73.8 | Web Design 2 77.5



/* ============================================================================
   PART 6 - JOINS AND SUBQUERIES
   ============================================================================ */

-- 6.1 INNER JOIN = only rows that match in BOTH tables
SELECT s.FirstName, c.CourseName, e.Marks
FROM dbo.Enrollments e
INNER JOIN dbo.Students s ON s.StudentID = e.StudentID
INNER JOIN dbo.Courses  c ON c.CourseID  = e.CourseID
ORDER BY s.FirstName, c.CourseName;                      -- 11 rows

-- 6.2 LEFT JOIN = ALL rows from the left table, even without a match (NULL on the right)
SELECT s.FirstName, c.CourseName
FROM dbo.Students s
LEFT JOIN dbo.Enrollments e ON e.StudentID = s.StudentID
LEFT JOIN dbo.Courses     c ON c.CourseID  = e.CourseID
ORDER BY s.FirstName;                                    -- 12 rows: Isha appears with NULL course

-- 6.3 Students who have NOT joined any course  (LEFT JOIN + IS NULL)
SELECT s.StudentID, s.FirstName
FROM dbo.Students s
LEFT JOIN dbo.Enrollments e ON e.StudentID = s.StudentID
WHERE e.EnrollmentID IS NULL;                            -- 1 row: Isha

-- 6.4 Total fee collected per course  (fee x number of students)
SELECT c.CourseName, COUNT(*) AS Students, SUM(c.Fee) AS TotalFee
FROM dbo.Courses c JOIN dbo.Enrollments e ON e.CourseID = c.CourseID
GROUP BY c.CourseName ORDER BY TotalFee DESC;
-- EXPECTED: SQL Basics 15000 | Python 12000 | Web Design 7000 | Excel 2000   (total 36000)

-- 6.5 Subquery = a query inside a query.  Students scoring above the overall average:
SELECT s.FirstName, e.Marks
FROM dbo.Enrollments e JOIN dbo.Students s ON s.StudentID = e.StudentID
WHERE e.Marks > (SELECT AVG(Marks * 1.0) FROM dbo.Enrollments)        -- average = 76.67
ORDER BY e.Marks DESC;                                                -- 85, 92, 78, 88, 81 -> 5 rows

-- 6.6 IN with a subquery.  Students who joined the "Python" course:
SELECT FirstName FROM dbo.Students
WHERE StudentID IN (SELECT e.StudentID FROM dbo.Enrollments e JOIN dbo.Courses c ON c.CourseID = e.CourseID
                    WHERE c.CourseName = N'Python');                  -- Aarav, Sneha, Arjun



/* ============================================================================
   PART 7 - INSERT, UPDATE, DELETE  (changing data)
   ============================================================================ */

BEGIN TRANSACTION;

    -- INSERT a new student
    INSERT INTO dbo.Students (FirstName, LastName, Email, City) VALUES (N'Neha', N'Joshi', N'neha@mail.com', N'Pune');

    -- UPDATE: ALWAYS use WHERE (without it every row changes!)
    UPDATE dbo.Students SET City = N'Bengaluru' WHERE FirstName = N'Isha';
    UPDATE dbo.Courses  SET Fee = Fee * 1.10 WHERE CourseName = N'Excel';      -- 10% increase

    -- DELETE: ALWAYS use WHERE
    DELETE FROM dbo.Enrollments WHERE Marks IS NULL;                           -- removes 2 rows

    SELECT COUNT(*) AS StudentsNow FROM dbo.Students;        -- 9 (inside the transaction)
    SELECT COUNT(*) AS EnrollmentsNow FROM dbo.Enrollments;  -- 9

ROLLBACK TRANSACTION;     -- undo everything above

SELECT COUNT(*) AS StudentsAfter FROM dbo.Students;          -- back to 8
SELECT COUNT(*) AS EnrollmentsAfter FROM dbo.Enrollments;    -- back to 11



/* ============================================================================
   PART 8 - VIEW, STORED PROCEDURE, INDEX
   ============================================================================ */

-- 8.1 VIEW = a saved SELECT you can query like a table (hides the joins)
CREATE VIEW dbo.vw_StudentResults
AS
SELECT s.StudentID, s.FirstName + N' ' + s.LastName AS StudentName, c.CourseName, e.Marks,
       CASE WHEN e.Marks IS NULL THEN 'Pending'
            WHEN e.Marks >= 85 THEN 'A' WHEN e.Marks >= 70 THEN 'B'
            WHEN e.Marks >= 60 THEN 'C' ELSE 'D' END AS Grade
FROM dbo.Enrollments e
JOIN dbo.Students s ON s.StudentID = e.StudentID
JOIN dbo.Courses  c ON c.CourseID  = e.CourseID;


SELECT * FROM dbo.vw_StudentResults WHERE Grade = 'A';       -- 3 rows: Aarav, Diya, Sneha


-- 8.2 STORED PROCEDURE = a saved block of code you run with EXEC (can take parameters)
CREATE PROCEDURE dbo.usp_EnrollStudent
    @StudentID INT,
    @CourseID  INT
AS
BEGIN
    SET NOCOUNT ON;                                    -- hide "n rows affected" messages

    IF NOT EXISTS (SELECT 1 FROM dbo.Students WHERE StudentID = @StudentID)
        THROW 50001, 'Student does not exist.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Courses WHERE CourseID = @CourseID)
        THROW 50002, 'Course does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Enrollments WHERE StudentID = @StudentID AND CourseID = @CourseID)
        THROW 50003, 'Student is already enrolled in this course.', 1;

    INSERT INTO dbo.Enrollments (StudentID, CourseID) VALUES (@StudentID, @CourseID);
    SELECT 'Enrolled successfully' AS Result;
END


-- Test it (inside a transaction that we undo, so the data stays the same)
BEGIN TRANSACTION;
    EXEC dbo.usp_EnrollStudent @StudentID = 8, @CourseID = 1;      -- Isha joins SQL Basics: "Enrolled successfully"
    SELECT COUNT(*) AS EnrollmentsNow FROM dbo.Enrollments;        -- 12
ROLLBACK TRANSACTION;


-- Test the error handling: TRY...CATCH catches the error instead of stopping the script
BEGIN TRY
    EXEC dbo.usp_EnrollStudent @StudentID = 1, @CourseID = 1;      -- Aarav is already in SQL Basics
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNo, ERROR_MESSAGE() AS ErrorMessage;   -- 50003, "Student is already enrolled..."
END CATCH;


-- 8.3 INDEX = a sorted "book index" that makes searches faster on big tables
CREATE INDEX IX_Enrollments_StudentID ON dbo.Enrollments (StudentID);
CREATE INDEX IX_Students_City         ON dbo.Students (City);
-- (Primary keys and UNIQUE constraints already create indexes automatically.)



/* ============================================================================
   PART 9 - Basic QUESTIONS  
   ============================================================================ */


--Q1.  Show all courses with a fee above 3000.
-- A1 (expected 2 rows: Python 4000, Web Design 3500)
SELECT CourseName, Fee FROM dbo.Courses WHERE Fee > 3000;

-- Q2.  Show students whose last name starts with 'S'.
-- A2 (expected 2 rows: Aarav Sharma, Kabir Singh)
SELECT FirstName, LastName FROM dbo.Students WHERE LastName LIKE N'S%';

-- Q3.  Show the 2 most expensive courses.
-- A3 (Python 4000, Web Design 3500)
SELECT TOP (2) CourseName, Fee FROM dbo.Courses ORDER BY Fee DESC;

-- Q4.  How many students joined in January 2026?
-- A4 (expected 4: IDs 1, 2, 3, 4)
SELECT COUNT(*) AS JoinedInJanuary FROM dbo.Students WHERE JoinedOn >= '2026-01-01' AND JoinedOn < '2026-02-01';

--Q5.  Show the highest marks in each course.
-- A5 (SQL Basics 92, Python 88, Web Design 81, Excel NULL)
SELECT c.CourseName, MAX(e.Marks) AS HighestMarks
FROM dbo.Courses c LEFT JOIN dbo.Enrollments e ON e.CourseID = c.CourseID
GROUP BY c.CourseName;

--Q6.  Show students who have marks below 60.
-- A6 (expected 1 row: Kabir 55)
SELECT s.FirstName, e.Marks FROM dbo.Enrollments e JOIN dbo.Students s ON s.StudentID = e.StudentID WHERE e.Marks < 60;

--Q7.  Show each student's full name and the number of courses they joined (include students with 0).
-- A7 (Isha has 0; Aarav, Rohan, Sneha, Arjun have 2; Diya, Kabir, Meera have 1)
SELECT s.FirstName + N' ' + s.LastName AS StudentName, COUNT(e.EnrollmentID) AS CoursesJoined
FROM dbo.Students s LEFT JOIN dbo.Enrollments e ON e.StudentID = s.StudentID
GROUP BY s.StudentID, s.FirstName, s.LastName
ORDER BY CoursesJoined DESC, StudentName;
-- COUNT(e.EnrollmentID) counts only real matches, so Isha gets 0 (COUNT(*) would wrongly give 1).

-- Q8.  Show the course with the most students.
-- A8 (SQL Basics with 5 students)
SELECT TOP (1) c.CourseName, COUNT(*) AS Students
FROM dbo.Courses c JOIN dbo.Enrollments e ON e.CourseID = c.CourseID
GROUP BY c.CourseName ORDER BY COUNT(*) DESC;

--Q9.  Show students from Delhi with their course names.
-- A9 (Rohan: SQL Basics, Web Design | Kabir: SQL Basics)
SELECT s.FirstName, c.CourseName
FROM dbo.Students s JOIN dbo.Enrollments e ON e.StudentID = s.StudentID JOIN dbo.Courses c ON c.CourseID = e.CourseID
WHERE s.City = N'Delhi';

--Q10. Show the average marks of each student (ignore pending exams), best first.
-- A10 (Diya 92.0, Sneha 88.0, Aarav 81.5, Meera 81.0, Rohan 70.5, Arjun 70.0, Kabir 55.0)
SELECT s.FirstName, AVG(e.Marks * 1.0) AS AvgMarks
FROM dbo.Students s JOIN dbo.Enrollments e ON e.StudentID = s.StudentID
WHERE e.Marks IS NOT NULL
GROUP BY s.FirstName ORDER BY AvgMarks DESC;



