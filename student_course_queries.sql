-- Student course database: practice queries (MySQL)

CREATE DATABASE IF NOT EXISTS college_db;
USE college_db;

CREATE TABLE students (
  student_id INT PRIMARY KEY,
  name VARCHAR(50),
  city VARCHAR(50)
);

CREATE TABLE courses (
  course_id INT PRIMARY KEY,
  course_name VARCHAR(50),
  credits INT
);

CREATE TABLE enrolments (
  enrol_id INT PRIMARY KEY,
  student_id INT,
  course_id INT,
  marks INT,
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO students VALUES
(1, 'Aman', 'Delhi'), (2, 'Riya', 'Ghaziabad'),
(3, 'Karan', 'Noida'), (4, 'Sneha', 'Delhi');

INSERT INTO courses VALUES
(101, 'Databases', 4), (102, 'Python', 3), (103, 'Networks', 3);

INSERT INTO enrolments VALUES
(1, 1, 101, 78), (2, 1, 102, 85), (3, 2, 101, 66),
(4, 2, 103, 72), (5, 3, 102, 90), (6, 4, 101, 55);

-- 1. Filter and sort
SELECT * FROM students WHERE city = 'Delhi' ORDER BY name;

-- 2. Join: student names with course names and marks
SELECT s.name, c.course_name, e.marks
FROM enrolments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id;

-- 3. Aggregation: average marks per course
SELECT c.course_name, AVG(e.marks) AS avg_marks
FROM enrolments e
JOIN courses c ON e.course_id = c.course_id
GROUP BY c.course_name;

-- 4. GROUP BY with HAVING: courses with average above 70
SELECT c.course_name, AVG(e.marks) AS avg_marks
FROM enrolments e
JOIN courses c ON e.course_id = c.course_id
GROUP BY c.course_name
HAVING AVG(e.marks) > 70;

-- 5. Subquery: students scoring above the overall average
SELECT DISTINCT s.name
FROM students s
JOIN enrolments e ON s.student_id = e.student_id
WHERE e.marks > (SELECT AVG(marks) FROM enrolments);

-- 6. LEFT JOIN: students with no enrolment (empty here, but shows the idea)
SELECT s.name
FROM students s
LEFT JOIN enrolments e ON s.student_id = e.student_id
WHERE e.enrol_id IS NULL;

-- 7. Count of courses per student
SELECT s.name, COUNT(e.course_id) AS courses_taken
FROM students s
JOIN enrolments e ON s.student_id = e.student_id
GROUP BY s.name;

-- 8. Top scorer per course
SELECT c.course_name, s.name, e.marks
FROM enrolments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE e.marks = (
  SELECT MAX(marks) FROM enrolments WHERE course_id = e.course_id
);
-- 9. CASE: assign a grade band to each result
SELECT s.name, c.course_name, e.marks,
  CASE
    WHEN e.marks >= 85 THEN 'A'
    WHEN e.marks >= 70 THEN 'B'
    WHEN e.marks >= 55 THEN 'C'
    ELSE 'D'
  END AS grade
FROM enrolments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY e.marks DESC;

-- 10. UPDATE and DELETE: change a mark, then remove a record
UPDATE enrolments SET marks = 60 WHERE enrol_id = 6;
DELETE FROM enrolments WHERE enrol_id = 3;

-- 11. VIEW: save a reusable report of average marks per student
CREATE VIEW student_summary AS
SELECT s.name, COUNT(e.course_id) AS courses_taken, AVG(e.marks) AS avg_marks
FROM students s
JOIN enrolments e ON s.student_id = e.student_id
GROUP BY s.name;

SELECT * FROM student_summary WHERE avg_marks > 70;
