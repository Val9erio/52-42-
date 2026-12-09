-- ============================================================================
-- Практична робота №12: DML (INSERT, UPDATE, DELETE і простий SELECT)
-- СУБД: PostgreSQL
-- ============================================================================

-- 1. Наповнення таблиць довідників (кафедри та курси)
INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'),
    ('FIZ', 'Фізика');

INSERT INTO college.courses (department_id, code, title, credits) VALUES
    (1, 'DB', 'Бази даних', 4),
    (1, 'WEB', 'Вебтехнології', 3);

-- 2. Додавання студентів (з використанням RETURNING для отримання згенерованих ID)
-- Припускаємо, що таблиця college.students має стовпці (student_id, full_name, email, enrollment_year)
-- Якщо student_id генерується автоматично (SERIAL / IDENTITY), використовуємо RETURNING:
INSERT INTO college.students (student_id, full_name, email, enrollment_year) VALUES
    (101, 'Коваленко Олександр Ігорович', 'kovalenko.o@college.edu.ua', 2024),
    (102, 'Шевченко Марія Василівна', 'shevchenko.m@college.edu.ua', 2024),
    (103, 'Бондаренко Дмитро Сергійович', 'bondarenko.d@college.edu.ua', 2023),
    (104, 'Мельник Анна Андріївна', 'melnyk.a@college.edu.ua', 2025)
RETURNING student_id, full_name, email;

-- Додавання записів про реєстрацію студентів на курси
INSERT INTO college.enrollments (student_id, course_id, status, grade) VALUES
    (101, 1, 'active', NULL),
    (101, 2, 'active', NULL),
    (102, 1, 'active', NULL),
    (103, 2, 'completed', 92);

-- Перевірка стану таблиці enrollments ДО оновлення
SELECT enrollment_id, student_id, course_id, status, grade
FROM college.enrollments
ORDER BY enrollment_id;

-- 3. Безпечне оновлення запису за умовою WHERE
UPDATE college.enrollments
SET status = 'completed',
    grade = 95
WHERE course_id = 1 AND student_id = 101;

-- Перевірка стану таблиці enrollments ПІСЛЯ оновлення
SELECT enrollment_id, student_id, course_id, status, grade
FROM college.enrollments
ORDER BY enrollment_id;

-- 4. Видалення одного запису за умовою WHERE
-- Видаляємо студента без активних реєстрацій (student_id = 104)
-- або реєстрацію конкретного студента:
DELETE FROM college.enrollments
WHERE student_id = 102 AND course_id = 1;

DELETE FROM college.students
WHERE student_id = 104;

-- 5. Базові запити SELECT із псевдонімами, обчислюваними стовпцями та сортуванням

-- Запит 5.1: Список курсів із розрахунком академічних годин (1 кредит ЄКТС = 30 годин)
SELECT
    code AS "Код курсу",
    title AS "Назва дисципліни",
    credits AS "Кредити",
    credits * 30 AS "Загальна кількість годин"
FROM college.courses
ORDER BY credits DESC, title ASC;

-- Запит 5.2: Інформація про студентів та тривалість їхнього навчання (станом на 2026 рік)
SELECT
    student_id AS "ID студента",
    full_name AS "ПІБ студента",
    enrollment_year AS "Рік вступу",
    (2026 - enrollment_year + 1) AS "Курс навчання"
FROM college.students
ORDER BY enrollment_year ASC, full_name ASC;

-- Запит 5.3: Оцінки студентів за 100-бальною та 5-бальною шкалами (обчислюваний стовпець)
SELECT
    student_id AS "ID студента",
    course_id AS "ID курсу",
    status AS "Статус",
    grade AS "Бал (100)",
    ROUND(grade / 20.0, 1) AS "Оцінка (5-бальна)"
FROM college.enrollments
WHERE grade IS NOT NULL
ORDER BY grade DESC;

-- Запит 5.4: Каталог кафедр із форматованим описом (конкатенація рядків)
SELECT
    department_id AS "ID",
    code || ' — ' || name AS "Повна назва кафедри"
FROM college.departments
ORDER BY code ASC;

-- Запит 5.5: Реєстрації на курси з обчисленням статусу атестації
SELECT
    enrollment_id AS "№ запису",
    student_id AS "Студент",
    course_id AS "Курс",
    status AS "Поточний статус",
    COALESCE(grade, 0) AS "Поточний бал"
FROM college.enrollments
ORDER BY status ASC, student_id ASC;
