-- TASK 1.3 — Data Manipulation

-- 1.3a  Insert sample data -----------------------------------

INSERT INTO Advisors (advisor_name, advisor_email) VALUES
    ('Dr. Sharma',  'sharma@university.edu'),
    ('Dr. Patel',   'patel@university.edu');

INSERT INTO Instructors (instructor_name, instructor_email) VALUES
    ('Prof. Kumar',  'kumar@university.edu'),
    ('Prof. Reddy',  'reddy@university.edu');

INSERT INTO Courses (course_code, course_name, instructor_name) VALUES
    ('CS101', 'Introduction to Programming', 'Prof. Kumar'),
    ('CS202', 'Data Structures',             'Prof. Reddy');

INSERT INTO Students (student_id, student_name, department, advisor_name) VALUES
    (1, 'Alice Nair',   'Computer Science', 'Dr. Sharma'),
    (2, 'Bob Rao',      'Computer Science', 'Dr. Patel'),
    (3, 'Carol Mehta',  'Electrical Engg',  'Dr. Sharma');

INSERT INTO Enrollments (student_id, course_code, enrollment_year, marks_obtained) VALUES
    (1, 'CS101', 2025, 78.00),
    (1, 'CS202', 2025, 55.00),
    (2, 'CS101', 2025, 30.00),
    (3, 'CS202', 2024, 88.00);

-- 1.3b  Update one instructor's email (targeted by primary key) ------
UPDATE Instructors
SET    instructor_email = 'kumar.new@university.edu'
WHERE  instructor_name  = 'Prof. Kumar';

-- 1.3c  Delete enrollment records where marks < 35 ------------------
DELETE FROM Enrollments
WHERE marks_obtained < 35;

-- 1.3d  Bulk-remove all rows from the old flat table ----------------
DELETE FROM StudentRecords;


-- ============================================================
-- TASK 1.4 — Advanced Querying
-- ============================================================

-- 1.4a  IN operator: students enrolled in CS101, CS202, or CS303 ----
SELECT s.student_name, c.course_name
FROM   Students    s
JOIN   Enrollments e ON s.student_id  = e.student_id
JOIN   Courses     c ON e.course_code = c.course_code
WHERE  e.course_code IN ('CS101', 'CS202', 'CS303');

-- 1.4b  BETWEEN and IS NOT NULL ------------------------------------
SELECT s.student_id, s.student_name, s.advisor_name,
       e.marks_obtained
FROM   Students    s
JOIN   Enrollments e ON s.student_id = e.student_id
JOIN   Advisors    a ON s.advisor_name = a.advisor_name
WHERE  e.marks_obtained BETWEEN 60 AND 85
  AND  a.advisor_email IS NOT NULL;

-- 1.4c  GROUP BY / HAVING: departments with avg marks > 55 ---------
SELECT s.department,
       AVG(e.marks_obtained) AS avg_marks,
       MIN(e.marks_obtained) AS min_marks,
       MAX(e.marks_obtained) AS max_marks
FROM   Students    s
JOIN   Enrollments e ON s.student_id = e.student_id
GROUP  BY s.department
HAVING AVG(e.marks_obtained) > 55;

-- 1.4d  INNER JOIN then LEFT JOIN ----------------------------------
-- Inner join: only students with enrollments
SELECT s.student_name, c.course_name, e.marks_obtained
FROM   Students    s
INNER JOIN Enrollments e ON s.student_id  = e.student_id
INNER JOIN Courses     c ON e.course_code = c.course_code;

-- Left join: all students; course_name is NULL if no enrollment
SELECT s.student_name, c.course_name, e.marks_obtained
FROM   Students    s
LEFT JOIN Enrollments e ON s.student_id  = e.student_id
LEFT JOIN Courses     c ON e.course_code = c.course_code;

-- 1.4e  Correlated subquery: students above dept average -----------
SELECT s.student_name, e.marks_obtained, s.department
FROM   Students    s
JOIN   Enrollments e ON s.student_id = e.student_id
WHERE  e.marks_obtained > (
    SELECT AVG(e2.marks_obtained)
    FROM   Students    s2
    JOIN   Enrollments e2 ON s2.student_id = e2.student_id
    WHERE  s2.department = s.department
);

-- 1.4f  EXCEPT: student_ids in 2024 enrollments but NOT in 2025 ----
SELECT student_id FROM Enrollments WHERE enrollment_year = 2024
EXCEPT
SELECT student_id FROM Enrollments WHERE enrollment_year = 2025;

-- 1.4g  Correlated subquery: second-highest scorer per department --
SELECT s.student_name, s.department, e.marks_obtained
FROM   Students    s
JOIN   Enrollments e ON s.student_id = e.student_id
WHERE  e.marks_obtained = (
    SELECT MAX(e2.marks_obtained)
    FROM   Students    s2
    JOIN   Enrollments e2 ON s2.student_id = e2.student_id
    WHERE  s2.department = s.department
      AND  e2.marks_obtained < (
          SELECT MAX(e3.marks_obtained)
          FROM   Students    s3
          JOIN   Enrollments e3 ON s3.student_id = e3.student_id
          WHERE  s3.department = s.department
      )
);

-- 1.4h  Window functions: ROW_NUMBER, RANK, DENSE_RANK per dept ----
SELECT s.student_name,
       s.department,
       e.marks_obtained,
       ROW_NUMBER() OVER (PARTITION BY s.department
                          ORDER BY e.marks_obtained DESC) AS row_num,
       RANK()       OVER (PARTITION BY s.department
                          ORDER BY e.marks_obtained DESC) AS rnk,
       DENSE_RANK() OVER (PARTITION BY s.department
                          ORDER BY e.marks_obtained DESC) AS dense_rnk
FROM   Students    s
JOIN   Enrollments e ON s.student_id = e.student_id;


-- TASK 1.5 — Transactions and Isolation
-- 1.5a  Transfer student 1 from CS101 to CS404 ------------------
BEGIN;

DELETE FROM Enrollments
WHERE  student_id  = 1
  AND  course_code = 'CS101';

-- If the INSERT fails (e.g. CS404 does not exist), the whole
-- transaction rolls back, preserving data consistency.
INSERT INTO Enrollments (student_id, course_code, enrollment_year, marks_obtained)
VALUES (1, 'CS404', 2025, NULL);

-- On success commit; on any error the application issues ROLLBACK.
COMMIT;

