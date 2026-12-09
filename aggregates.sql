-- ============================================================================
-- Практична робота №11: Агрегація, групування та операції над множинами
-- Схема: college (PostgreSQL)
-- ============================================================================

SET search_path TO college, public;

-- ----------------------------------------------------------------------------
-- 1. Звіти з використанням агрегатних функцій, GROUP BY та HAVING
-- ----------------------------------------------------------------------------

-- 1.1. Кількість курсів у кожному підрозділі (COUNT, GROUP BY)
SELECT
    department_id,
    COUNT(*) AS courses_count
FROM college.courses
GROUP BY department_id
ORDER BY department_id;

-- 1.2. Середня кількість кредитів курсів (AVG)
SELECT
    ROUND(AVG(credits)::numeric, 2) AS avg_credits
FROM college.courses;

-- 1.3. Мінімальна та максимальна оцінка серед реєстрацій (MIN, MAX)
SELECT
    MIN(grade) AS min_grade,
    MAX(grade) AS max_grade
FROM college.enrollments;

-- 1.4. Сумарна кількість реєстрацій на курс із фільтрацією HAVING
SELECT
    course_id,
    COUNT(*) AS total_enrollments
FROM college.enrollments
GROUP BY course_id
HAVING COUNT(*) >= 2
ORDER BY course_id;

-- ----------------------------------------------------------------------------
-- 2. Відмінність WHERE від HAVING на одному запиті двома способами
-- Базовий запит з умови:
-- SELECT course_id, COUNT(*) AS enrollments
-- FROM college.enrollments
-- GROUP BY course_id
-- HAVING COUNT(*) >= 2;
-- ----------------------------------------------------------------------------

-- Варіант А (з HAVING): спочатку групуємо всі реєстрації за course_id та рахуємо їх,
-- а потім відбираємо лише ті курси, де загальна кількість реєстрацій >= 2.
SELECT
    course_id,
    COUNT(*) AS enrollments
FROM college.enrollments
GROUP BY course_id
HAVING COUNT(*) >= 2
ORDER BY course_id;

-- Варіант Б (з WHERE перед GROUP BY): спочатку фільтруємо вихідні рядки
-- (наприклад, беремо лише реєстрації зі статусом 'completed' або з виставленою оцінкою),
-- потім групуємо за course_id і відфільтровуємо групи через HAVING.
-- Зверніть увагу: фільтрувати результат COUNT(*) у WHERE не можна, бо WHERE працює
-- до агрегації на рівні окремих рядків.
SELECT
    course_id,
    COUNT(*) AS completed_enrollments
FROM college.enrollments
WHERE status = 'completed'
GROUP BY course_id
HAVING COUNT(*) >= 1
ORDER BY course_id;

-- ----------------------------------------------------------------------------
-- 3. Операції над множинами: UNION, UNION ALL, INTERSECT, EXCEPT
-- Приклад: порівняння кодів курсів першого та другого підрозділів
-- ----------------------------------------------------------------------------

-- UNION: об'єднання множин із видаленням дублікатів
SELECT code FROM college.courses WHERE department_id = 1
UNION
SELECT code FROM college.courses WHERE department_id = 2
ORDER BY code;

-- UNION ALL: об'єднання множин зі збереженням усіх рядків (включно з дублікатами)
SELECT code FROM college.courses WHERE department_id = 1
UNION ALL
SELECT code FROM college.courses WHERE department_id = 2
ORDER BY code;

-- INTERSECT: перетин множин (спільні коди курсів в обох підрозділах)
SELECT code FROM college.courses WHERE department_id = 1
INTERSECT
SELECT code FROM college.courses WHERE department_id = 2
ORDER BY code;

-- EXCEPT: різниця множин (коди курсів 1-го підрозділу, яких немає у 2-му)
SELECT code FROM college.courses WHERE department_id = 1
EXCEPT
SELECT code FROM college.courses WHERE department_id = 2
ORDER BY code;

-- ----------------------------------------------------------------------------
-- 4. Прикладний звіт: «Топ курсів за кількістю студентів»
-- ----------------------------------------------------------------------------

SELECT
    c.course_id,
    c.code AS course_code,
    c.title AS course_title,
    COUNT(DISTINCT e.student_id) AS students_count,
    COUNT(e.enrollment_id) AS enrollments_count,
    ROUND(AVG(e.grade)::numeric, 2) AS avg_grade
FROM college.courses c
LEFT JOIN college.enrollments e
    ON e.course_id = c.course_id
GROUP BY c.course_id, c.code, c.title
ORDER BY students_count DESC, enrollments_count DESC, c.title ASC;
