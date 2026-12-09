-- ============================================================================
-- Практична робота №12: Нормалізація реляційних таблиць до 3НФ і BCNF
-- Схема: college_norm (PostgreSQL)
-- ============================================================================

DROP SCHEMA IF EXISTS college_norm CASCADE;
CREATE SCHEMA college_norm;
SET search_path TO college_norm, public;

-- 1. Довідник підрозділів (кафедр)
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    dept_code VARCHAR(15) NOT NULL UNIQUE,
    dept_name VARCHAR(120) NOT NULL
);

-- 2. Довідник викладачів (виділено при приведенні до BCNF, оскільки викладач
--    залежить від курсу/семестру, але визначає кафедру та контактний email)
CREATE TABLE instructors (
    instructor_id SERIAL PRIMARY KEY,
    instructor_name VARCHAR(120) NOT NULL,
    instructor_email VARCHAR(150) NOT NULL UNIQUE,
    department_id INT NOT NULL,
    CONSTRAINT fk_instructors_department
        FOREIGN KEY (department_id)
        REFERENCES departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 3. Довідник курсів (усунуто часткові та транзитивні залежності щодо реєстрації)
CREATE TABLE courses (
    course_id SERIAL PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    course_title VARCHAR(150) NOT NULL,
    credits INT NOT NULL CHECK (credits BETWEEN 1 AND 15),
    department_id INT NOT NULL,
    CONSTRAINT fk_courses_department
        FOREIGN KEY (department_id)
        REFERENCES departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 4. Довідник студентів (усунуто часткову залежність від student_id)
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    student_name VARCHAR(120) NOT NULL,
    student_email VARCHAR(150) NOT NULL UNIQUE,
    group_code VARCHAR(20) NOT NULL
);

-- 5. Таблиця реєстрацій на курси (зв'язок студент <-> курс із оцінкою та статусом)
CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    instructor_id INT NOT NULL,
    semester VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'completed', 'dropped')),
    grade INT CHECK (grade IS NULL OR (grade BETWEEN 0 AND 100)),
    CONSTRAINT uq_student_course_semester UNIQUE (student_id, course_id, semester),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id)
        REFERENCES students (student_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (course_id)
        REFERENCES courses (course_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_enrollments_instructor
        FOREIGN KEY (instructor_id)
        REFERENCES instructors (instructor_id)
        ON DELETE RESTRICT
);

-- Тестові дані для перевірки нормалізованої схеми
INSERT INTO departments (dept_code, dept_name) VALUES
    ('IT', 'Інформаційні технології'),
    ('MATH', 'Вища математика');

INSERT INTO instructors (instructor_name, instructor_email, department_id) VALUES
    ('Доц. Коваленко І.В.', 'kovalenko.iv@college.edu.ua', 1),
    ('Ст. викл. Ткаченко Н.П.', 'tkachenko.np@college.edu.ua', 1);

INSERT INTO courses (course_code, course_title, credits, department_id) VALUES
    ('DB', 'Бази даних', 4, 1),
    ('WEB', 'Вебтехнології', 3, 1);

INSERT INTO students (student_name, student_email, group_code) VALUES
    ('Мельник Олена', 'melnyk.o@college.edu.ua', 'ІПЗ-41'),
    ('Савченко Андрій', 'savchenko.a@college.edu.ua', 'ІПЗ-41');

INSERT INTO enrollments (student_id, course_id, instructor_id, semester, status, grade) VALUES
    (1, 1, 1, '2026-Q1', 'completed', 94),
    (2, 1, 1, '2026-Q1', 'active', NULL),
    (1, 2, 2, '2026-Q1', 'active', NULL);
