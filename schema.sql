-- schema.sql  —  BCNF Decomposition of StudentRecords
-- Table 1: Instructors
-- Resolves FD4: instructor_name → instructor_email
-- -----------------------------------------------------------
CREATE TABLE Instructors (
    instructor_name  VARCHAR(100) PRIMARY KEY,
    instructor_email VARCHAR(150) NOT NULL UNIQUE
);

-- -----------------------------------------------------------
-- Table 2: Courses
-- Resolves FD3: course_code → course_name, instructor_name
-- -----------------------------------------------------------
CREATE TABLE Courses (
    course_code      VARCHAR(10)  PRIMARY KEY,
    course_name      VARCHAR(150) NOT NULL,
    instructor_name  VARCHAR(100) NOT NULL,
    FOREIGN KEY (instructor_name) REFERENCES Instructors(instructor_name)
);

-- -----------------------------------------------------------
-- Table 3: Advisors
-- Resolves FD2: advisor_name → advisor_email
-- -----------------------------------------------------------
CREATE TABLE Advisors (
    advisor_name  VARCHAR(100) PRIMARY KEY,
    advisor_email VARCHAR(150) NOT NULL UNIQUE
);

-- -----------------------------------------------------------
-- Table 4: Students
-- Resolves FD1: student_id → student_name, department, advisor_name
-- -----------------------------------------------------------
CREATE TABLE Students (
    student_id   INT          PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    department   VARCHAR(100) NOT NULL,
    advisor_name VARCHAR(100),
    FOREIGN KEY (advisor_name) REFERENCES Advisors(advisor_name)
);

-- -----------------------------------------------------------
-- Table 5: Enrollments
-- Resolves FD5: (student_id, course_code) → enrollment_year, marks_obtained
-- -----------------------------------------------------------
CREATE TABLE Enrollments (
    student_id      INT            NOT NULL,
    course_code     VARCHAR(10)    NOT NULL,
    enrollment_year INT            NOT NULL DEFAULT 2025,
    marks_obtained  DECIMAL(5, 2),
    PRIMARY KEY (student_id, course_code),
    FOREIGN KEY (student_id)  REFERENCES Students(student_id),
    FOREIGN KEY (course_code) REFERENCES Courses(course_code)
);
