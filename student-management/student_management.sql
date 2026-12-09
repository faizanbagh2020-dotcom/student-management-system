-- ============================================================
-- STUDENT MANAGEMENT SYSTEM
-- Database: student_management
-- MySQL 8.0+ / MariaDB 10.4+ (phpMyAdmin compatible)
-- Includes schema, relationships, indexes, sample records,
-- views, and useful example queries.
-- ============================================================

CREATE DATABASE IF NOT EXISTS student_management
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_management;

SET FOREIGN_KEY_CHECKS = 0;

DROP VIEW IF EXISTS v_student_results;
DROP VIEW IF EXISTS v_student_fee_balance;
DROP VIEW IF EXISTS v_course_enrollment;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS fee_invoices;
DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS assessments;
DROP TABLE IF EXISTS attendance;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS semesters;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS programs;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. Departments
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_code VARCHAR(20) NOT NULL UNIQUE,
    department_name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Degree programs
CREATE TABLE programs (
    program_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    program_name VARCHAR(120) NOT NULL,
    degree_level ENUM('Diploma','Bachelor','Master','PhD') NOT NULL DEFAULT 'Bachelor',
    duration_years DECIMAL(3,1) NOT NULL DEFAULT 4.0,
    total_semesters TINYINT UNSIGNED NOT NULL DEFAULT 8,
    UNIQUE KEY uq_program_department (department_id, program_name),
    CONSTRAINT fk_program_department FOREIGN KEY (department_id)
      REFERENCES departments(department_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. Students
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    registration_no VARCHAR(40) NOT NULL UNIQUE,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    gender ENUM('Male','Female','Other','Prefer not to say') DEFAULT 'Prefer not to say',
    date_of_birth DATE,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30),
    address VARCHAR(255),
    city VARCHAR(80),
    admission_date DATE NOT NULL,
    program_id INT NOT NULL,
    current_semester TINYINT UNSIGNED DEFAULT 1,
    status ENUM('Active','Graduated','Suspended','Withdrawn') NOT NULL DEFAULT 'Active',
    emergency_contact_name VARCHAR(120),
    emergency_contact_phone VARCHAR(30),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_student_program FOREIGN KEY (program_id)
      REFERENCES programs(program_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. Instructors / faculty
CREATE TABLE instructors (
    instructor_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_no VARCHAR(40) NOT NULL UNIQUE,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30),
    department_id INT NOT NULL,
    designation VARCHAR(80),
    hire_date DATE,
    status ENUM('Active','Inactive') DEFAULT 'Active',
    CONSTRAINT fk_instructor_department FOREIGN KEY (department_id)
      REFERENCES departments(department_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. Academic semesters
CREATE TABLE semesters (
    semester_id INT AUTO_INCREMENT PRIMARY KEY,
    academic_year VARCHAR(20) NOT NULL,
    term ENUM('Spring','Summer','Fall','Winter') NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status ENUM('Upcoming','Current','Completed') DEFAULT 'Upcoming',
    UNIQUE KEY uq_academic_term (academic_year, term),
    CHECK (end_date >= start_date)
) ENGINE=InnoDB;

-- 6. Courses
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(30) NOT NULL UNIQUE,
    course_title VARCHAR(150) NOT NULL,
    department_id INT NOT NULL,
    credit_hours TINYINT UNSIGNED NOT NULL DEFAULT 3,
    description TEXT,
    CONSTRAINT fk_course_department FOREIGN KEY (department_id)
      REFERENCES departments(department_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. Student course registrations
CREATE TABLE enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    semester_id INT NOT NULL,
    instructor_id INT,
    enrollment_date DATE NOT NULL,
    status ENUM('Enrolled','Completed','Dropped') DEFAULT 'Enrolled',
    UNIQUE KEY uq_student_course_semester (student_id, course_id, semester_id),
    CONSTRAINT fk_enrollment_student FOREIGN KEY (student_id)
      REFERENCES students(student_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enrollment_course FOREIGN KEY (course_id)
      REFERENCES courses(course_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_enrollment_semester FOREIGN KEY (semester_id)
      REFERENCES semesters(semester_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_enrollment_instructor FOREIGN KEY (instructor_id)
      REFERENCES instructors(instructor_id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 8. Attendance
CREATE TABLE attendance (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id INT NOT NULL,
    attendance_date DATE NOT NULL,
    attendance_status ENUM('Present','Absent','Late','Excused') NOT NULL,
    remarks VARCHAR(255),
    UNIQUE KEY uq_attendance_day (enrollment_id, attendance_date),
    CONSTRAINT fk_attendance_enrollment FOREIGN KEY (enrollment_id)
      REFERENCES enrollments(enrollment_id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 9. Assessments (quiz, assignment, midterm, final, project)
CREATE TABLE assessments (
    assessment_id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    semester_id INT NOT NULL,
    assessment_title VARCHAR(120) NOT NULL,
    assessment_type ENUM('Quiz','Assignment','Midterm','Final','Project','Lab','Other') NOT NULL,
    total_marks DECIMAL(7,2) NOT NULL,
    assessment_date DATE,
    CONSTRAINT fk_assessment_course FOREIGN KEY (course_id)
      REFERENCES courses(course_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_assessment_semester FOREIGN KEY (semester_id)
      REFERENCES semesters(semester_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (total_marks > 0)
) ENGINE=InnoDB;

-- 10. Student marks / grades
CREATE TABLE grades (
    grade_id INT AUTO_INCREMENT PRIMARY KEY,
    assessment_id INT NOT NULL,
    enrollment_id INT NOT NULL,
    obtained_marks DECIMAL(7,2) NOT NULL,
    grade_letter VARCHAR(3),
    remarks VARCHAR(255),
    UNIQUE KEY uq_grade_assessment_student (assessment_id, enrollment_id),
    CONSTRAINT fk_grade_assessment FOREIGN KEY (assessment_id)
      REFERENCES assessments(assessment_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_grade_enrollment FOREIGN KEY (enrollment_id)
      REFERENCES enrollments(enrollment_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CHECK (obtained_marks >= 0)
) ENGINE=InnoDB;

-- 11. Fee invoices
CREATE TABLE fee_invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    semester_id INT NOT NULL,
    invoice_no VARCHAR(40) NOT NULL UNIQUE,
    fee_type ENUM('Tuition','Admission','Examination','Library','Transport','Hostel','Other') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    status ENUM('Unpaid','Partially Paid','Paid','Cancelled') DEFAULT 'Unpaid',
    description VARCHAR(255),
    CONSTRAINT fk_invoice_student FOREIGN KEY (student_id)
      REFERENCES students(student_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_invoice_semester FOREIGN KEY (semester_id)
      REFERENCES semesters(semester_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (amount >= 0),
    CHECK (due_date >= issue_date)
) ENGINE=InnoDB;

-- 12. Fee payments
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    receipt_no VARCHAR(40) NOT NULL UNIQUE,
    amount_paid DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_method ENUM('Cash','Bank Transfer','Card','Online','Other') DEFAULT 'Cash',
    transaction_reference VARCHAR(100),
    received_by VARCHAR(120),
    CONSTRAINT fk_payment_invoice FOREIGN KEY (invoice_id)
      REFERENCES fee_invoices(invoice_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (amount_paid > 0)
) ENGINE=InnoDB;

-- 13. Basic system users (store password hashes, never plain passwords)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(60) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Admin','Registrar','Teacher','Student','Accountant') NOT NULL,
    linked_student_id INT NULL,
    linked_instructor_id INT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_student (linked_student_id),
    UNIQUE KEY uq_user_instructor (linked_instructor_id),
    CONSTRAINT fk_user_student FOREIGN KEY (linked_student_id)
      REFERENCES students(student_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_user_instructor FOREIGN KEY (linked_instructor_id)
      REFERENCES instructors(instructor_id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- Helpful indexes
CREATE INDEX idx_students_name ON students(last_name, first_name);
CREATE INDEX idx_students_status ON students(status);
CREATE INDEX idx_enrollments_semester ON enrollments(semester_id);
CREATE INDEX idx_attendance_date ON attendance(attendance_date);
CREATE INDEX idx_invoice_due_date ON fee_invoices(due_date);

-- ============================================================
-- SAMPLE DATA (safe to replace with your institution's data)
-- ============================================================

INSERT INTO departments (department_code, department_name, description) VALUES
('CS','Computer Science','Computing and software studies'),
('EE','Electrical Engineering','Electrical and electronic engineering'),
('BBA','Business Administration','Business and management studies');

INSERT INTO programs (department_id, program_name, degree_level, duration_years, total_semesters) VALUES
(1,'BS Computer Science','Bachelor',4,8),
(2,'BS Electrical Engineering','Bachelor',4,8),
(3,'BBA','Bachelor',4,8);

INSERT INTO students
(registration_no, first_name, last_name, gender, date_of_birth, email, phone, address, city, admission_date, program_id, current_semester, status, emergency_contact_name, emergency_contact_phone)
VALUES
('CS-2024-001','Faizan','Ahmad','Male','2004-04-15','faizan@example.com','03001234567','University Road','Mardan','2024-09-01',1,5,'Active','Ahmad Khan','03007654321'),
('CS-2024-002','Ayesha','Khan','Female','2005-02-10','ayesha@example.com','03011234567','City Area','Mardan','2024-09-01',1,5,'Active','Khan','03017654321'),
('EE-2024-001','Usman','Ali','Male','2004-08-20','usman@example.com','03021234567','Main Road','Peshawar','2024-09-01',2,5,'Active','Ali','03027654321');

INSERT INTO instructors
(employee_no, first_name, last_name, email, phone, department_id, designation, hire_date)
VALUES
('EMP-CS-001','Tariq','Sadat','tariq@example.edu','09100000001',1,'Assistant Professor','2018-09-01'),
('EMP-CS-002','Sana','Ullah','sana@example.edu','09100000002',1,'Lecturer','2021-02-01'),
('EMP-EE-001','Imran','Khan','imran@example.edu','09100000003',2,'Lecturer','2020-01-15');

INSERT INTO semesters (academic_year, term, start_date, end_date, status) VALUES
('2024-2025','Fall','2024-09-01','2025-01-15','Completed'),
('2025-2026','Spring','2026-02-01','2026-06-15','Completed'),
('2026-2027','Fall','2026-09-01','2027-01-15','Current');

INSERT INTO courses (course_code, course_title, department_id, credit_hours, description) VALUES
('CS101','Programming Fundamentals',1,3,'Introduction to programming'),
('CS201','Data Structures',1,3,'Linear and non-linear data structures'),
('CS301','Database Systems',1,3,'Database design and SQL'),
('CS305','Computer Networks',1,3,'Computer networking concepts'),
('EE201','Circuit Analysis',2,4,'Fundamentals of electrical circuits');

INSERT INTO enrollments (student_id, course_id, semester_id, instructor_id, enrollment_date, status) VALUES
(1,2,3,1,'2026-09-05','Enrolled'),
(1,3,3,2,'2026-09-05','Enrolled'),
(1,4,3,1,'2026-09-05','Enrolled'),
(2,2,3,1,'2026-09-05','Enrolled'),
(2,3,3,2,'2026-09-05','Enrolled'),
(3,5,3,3,'2026-09-05','Enrolled');

INSERT INTO attendance (enrollment_id, attendance_date, attendance_status, remarks) VALUES
(1,'2026-09-07','Present',''),
(1,'2026-09-09','Present',''),
(1,'2026-09-11','Absent','Not present'),
(2,'2026-09-07','Present',''),
(2,'2026-09-09','Late','Arrived late');

INSERT INTO assessments (course_id, semester_id, assessment_title, assessment_type, total_marks, assessment_date) VALUES
(2,3,'Quiz 1','Quiz',10,'2026-10-01'),
(2,3,'Midterm Exam','Midterm',30,'2026-11-01'),
(3,3,'Database Assignment 1','Assignment',20,'2026-10-15');

INSERT INTO grades (assessment_id, enrollment_id, obtained_marks, grade_letter, remarks) VALUES
(1,1,8,'A','Good'),
(2,1,24,'B','Good performance'),
(3,2,17,'A','Very good');

INSERT INTO fee_invoices (student_id, semester_id, invoice_no, fee_type, amount, issue_date, due_date, status, description) VALUES
(1,3,'INV-2026-001','Tuition',45000,'2026-09-01','2026-09-30','Partially Paid','Fall semester tuition'),
(1,3,'INV-2026-002','Library',2000,'2026-09-01','2026-09-30','Unpaid','Library fee'),
(2,3,'INV-2026-003','Tuition',45000,'2026-09-01','2026-09-30','Paid','Fall semester tuition');

INSERT INTO payments (invoice_id, receipt_no, amount_paid, payment_date, payment_method, transaction_reference, received_by) VALUES
(1,'REC-2026-001',20000,'2026-09-10','Bank Transfer','BANK-12345','Accounts Office'),
(3,'REC-2026-002',45000,'2026-09-12','Cash',NULL,'Accounts Office');

-- Demo login records are intentionally NOT inserted.
-- Create real users from your application using secure password hashing.

-- ============================================================
-- VIEWS / REPORTS
-- ============================================================

CREATE VIEW v_student_results AS
SELECT
    s.student_id,
    s.registration_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_code,
    c.course_title,
    sem.academic_year,
    sem.term,
    a.assessment_title,
    a.total_marks,
    g.obtained_marks,
    g.grade_letter
FROM grades g
JOIN assessments a ON a.assessment_id = g.assessment_id
JOIN enrollments e ON e.enrollment_id = g.enrollment_id
JOIN students s ON s.student_id = e.student_id
JOIN courses c ON c.course_id = a.course_id
JOIN semesters sem ON sem.semester_id = a.semester_id;

CREATE VIEW v_student_fee_balance AS
SELECT
    s.student_id,
    s.registration_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    fi.invoice_id,
    fi.invoice_no,
    fi.fee_type,
    fi.amount AS invoice_amount,
    COALESCE(SUM(p.amount_paid), 0) AS total_paid,
    fi.amount - COALESCE(SUM(p.amount_paid), 0) AS balance
FROM fee_invoices fi
JOIN students s ON s.student_id = fi.student_id
LEFT JOIN payments p ON p.invoice_id = fi.invoice_id
GROUP BY s.student_id, s.registration_no, s.first_name, s.last_name,
         fi.invoice_id, fi.invoice_no, fi.fee_type, fi.amount;

CREATE VIEW v_course_enrollment AS
SELECT
    c.course_code,
    c.course_title,
    sem.academic_year,
    sem.term,
    COUNT(e.enrollment_id) AS enrolled_students
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
LEFT JOIN semesters sem ON sem.semester_id = e.semester_id
GROUP BY c.course_id, c.course_code, c.course_title, sem.semester_id,
         sem.academic_year, sem.term;

-- ============================================================
-- USEFUL EXAMPLE QUERIES
-- ============================================================

-- All students with their degree program and department:
-- SELECT s.registration_no, CONCAT(s.first_name,' ',s.last_name) AS student_name,
--        p.program_name, d.department_name, s.status
-- FROM students s
-- JOIN programs p ON p.program_id=s.program_id
-- JOIN departments d ON d.department_id=p.department_id;

-- Search for a student:
-- SELECT * FROM students
-- WHERE registration_no='CS-2024-001';

-- Attendance percentage for each course registration:
-- SELECT e.enrollment_id, s.registration_no, c.course_title,
--        ROUND(100 * SUM(a.attendance_status='Present') / NULLIF(COUNT(a.attendance_id),0), 2) AS present_percentage
-- FROM enrollments e
-- JOIN students s ON s.student_id=e.student_id
-- JOIN courses c ON c.course_id=e.course_id
-- LEFT JOIN attendance a ON a.enrollment_id=e.enrollment_id
-- GROUP BY e.enrollment_id, s.registration_no, c.course_title;

-- View student marks:
-- SELECT * FROM v_student_results;

-- View fee balances:
-- SELECT * FROM v_student_fee_balance;

-- View course enrollment totals:
-- SELECT * FROM v_course_enrollment;

-- Add a new student (change the sample values):
-- INSERT INTO students
-- (registration_no, first_name, last_name, email, admission_date, program_id)
-- VALUES ('CS-2026-010','New','Student','new.student@example.com','2026-09-01',1);
