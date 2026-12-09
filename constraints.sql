-- ============================================================================
-- Практична робота №10: Реалізація цілісності даних: ключі та обмеження
-- СУБД: PostgreSQL
-- ============================================================================

DROP SCHEMA IF EXISTS lab10 CASCADE;
CREATE SCHEMA lab10;
SET search_path TO lab10, public;

-- 1. Таблиця підрозділів / кафедр (батьківська для courses)
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL,
    budget NUMERIC(12, 2) NOT NULL DEFAULT 50000.00 CHECK (budget >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2. Таблиця курсів із FOREIGN KEY та ON DELETE RESTRICT
CREATE TABLE courses (
    course_id SERIAL PRIMARY KEY,
    department_id INT NOT NULL,
    code VARCHAR(15) NOT NULL UNIQUE,
    title VARCHAR(150) NOT NULL,
    credits INT NOT NULL DEFAULT 3 CHECK (credits BETWEEN 1 AND 15),
    max_students INT NOT NULL DEFAULT 30 CHECK (max_students > 0),
    CONSTRAINT fk_courses_department
        FOREIGN KEY (department_id)
        REFERENCES departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 3. Таблиця студентів (демонстрація UNIQUE та кількох NULL, а також DEFAULT і CHECK)
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(150) UNIQUE, -- У PostgreSQL UNIQUE допускає кілька NULL (якщо не вказано NULLS NOT DISTINCT)
    student_card_no VARCHAR(20) UNIQUE,
    enrollment_year INT NOT NULL DEFAULT EXTRACT(YEAR FROM CURRENT_DATE)::INT
        CHECK (enrollment_year BETWEEN 2000 AND 2100),
    gpa NUMERIC(3, 2) DEFAULT 0.00 CHECK (gpa >= 0.00 AND gpa <= 5.00)
);

-- 4. Окрема таблиця реєстрацій на курси з ON DELETE CASCADE
CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrolled_at DATE NOT NULL DEFAULT CURRENT_DATE,
    grade INT CHECK (grade IS NULL OR (grade BETWEEN 0 AND 100)),
    CONSTRAINT uq_student_course UNIQUE (student_id, course_id),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id)
        REFERENCES students (student_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (course_id)
        REFERENCES courses (course_id)
        ON DELETE CASCADE
);

-- ============================================================================
-- Заповнення валідними даними та перевірка DEFAULT і CHECK
-- ============================================================================

INSERT INTO departments (code, name)
VALUES ('IT', 'Інформаційні технології'); -- budget = 50000.00, is_active = TRUE за замовчуванням

INSERT INTO courses (department_id, code, title, credits)
VALUES (1, 'DB', 'Бази даних', 4); -- max_students = 30 за замовчуванням

-- Перевірка UNIQUE та NULL у students: вставляємо кількох студентів із NULL у email
INSERT INTO students (full_name, email, student_card_no, enrollment_year)
VALUES
    ('Іваненко Іван', NULL, 'KB-001', 2024),
    ('Петренко Петро', NULL, 'KB-002', 2024),
    ('Сидоренко Олена', 'olena@example.com', NULL, 2025),
    ('Коваленко Тарас', NULL, NULL, 2025);

SELECT student_id, full_name, email, student_card_no, enrollment_year, gpa
FROM students
ORDER BY student_id;

-- Реєструємо студентів на курс 'DB' (course_id = 1)
INSERT INTO enrollments (student_id, course_id, grade)
VALUES
    (1, 1, 90),
    (2, 1, NULL); -- grade допускає NULL за умовою CHECK

-- ============================================================================
-- Демонстрація ON DELETE RESTRICT (видалення підрозділу з курсом заборонене)
-- ============================================================================

-- Спроба видалити кафедру IT (id = 1), на яку посилається курс DB:
-- DELETE FROM departments WHERE department_id = 1;
-- Очікувана помилка:
-- ERROR:  update or delete on table "departments" violates foreign key constraint "fk_courses_department" on table "courses"
-- DETAIL:  Key (department_id)=(1) is still referenced from table "courses".

-- ============================================================================
-- Демонстрація ON DELETE CASCADE (видалення батьківського запису видаляє дочірні)
-- ============================================================================

SELECT * FROM enrollments WHERE student_id = 1;

DELETE FROM students WHERE student_id = 1;

-- Запис в enrollments для student_id = 1 буде видалений автоматично:
SELECT * FROM enrollments WHERE student_id = 1;

-- ============================================================================
-- Приклади команд, що порушують обмеження (для тестування в PostgreSQL)
-- ============================================================================

-- 1. PRIMARY KEY (дублікат ID):
-- INSERT INTO departments (department_id, code, name) VALUES (1, 'DUP', 'Дублікат');

-- 2. NOT NULL (порожнє обов'язкове поле):
-- INSERT INTO departments (code, name) VALUES (NULL, 'Без коду');

-- 3. UNIQUE (дублікат унікального значення):
-- INSERT INTO departments (code, name) VALUES ('IT', 'Ще один ІТ');

-- 4. FOREIGN KEY (неіснуючий department_id):
-- INSERT INTO courses (department_id, code, title, credits) VALUES (999, 'ERR', 'Помилковий курс', 3);

-- 5. CHECK (кредити поза діапазоном 1..15):
-- INSERT INTO courses (department_id, code, title, credits) VALUES (1, 'BAD', 'Некоректні кредити', 25);

-- 6. ON DELETE RESTRICT (видалення підрозділу, який має курси):
-- DELETE FROM departments WHERE department_id = 1;
