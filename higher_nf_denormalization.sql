-- ============================================================================
-- Практична робота №13: Вищі нормальні форми (4НФ, 5НФ) та денормалізація
-- СУБД: PostgreSQL
-- ============================================================================

DROP SCHEMA IF EXISTS p13_demo CASCADE;
CREATE SCHEMA p13_demo;
SET search_path TO p13_demo, public;

-- ----------------------------------------------------------------------------
-- 1-2. Декомпозиція до 4НФ (усунення багатозначних залежностей / MVD)
-- Приклад: фахівець має набір навичок (skills) та набір технологій (technologies),
-- які незалежні між собою в межах фахівця.
-- ----------------------------------------------------------------------------

CREATE TABLE specialists (
    specialist_id SERIAL PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL
);

CREATE TABLE specialist_skills (
    specialist_id INT NOT NULL REFERENCES specialists(specialist_id) ON DELETE CASCADE,
    skill_name VARCHAR(80) NOT NULL,
    PRIMARY KEY (specialist_id, skill_name)
);

CREATE TABLE specialist_technologies (
    specialist_id INT NOT NULL REFERENCES specialists(specialist_id) ON DELETE CASCADE,
    technology_name VARCHAR(80) NOT NULL,
    PRIMARY KEY (specialist_id, technology_name)
);

-- ----------------------------------------------------------------------------
-- 3. Приклад трійки «фахівець — технологія — тип проєкту» (аналіз 5НФ / JD)
-- Припустимо, сумісність задається дозволеними трійками:
-- фахівець може працювати з певною технологією лише на певному типі проєкту.
-- Якщо трійки не розкладаються без втрат на три пари (JOIN dependency не тривіальна),
-- зберігаємо таблицю дозволених трійок:
-- ----------------------------------------------------------------------------

CREATE TABLE project_types (
    project_type_code VARCHAR(30) PRIMARY KEY
);

CREATE TABLE specialist_tech_project_assignments (
    specialist_id INT NOT NULL REFERENCES specialists(specialist_id) ON DELETE CASCADE,
    technology_name VARCHAR(80) NOT NULL,
    project_type_code VARCHAR(30) NOT NULL REFERENCES project_types(project_type_code) ON DELETE RESTRICT,
    PRIMARY KEY (specialist_id, technology_name, project_type_code)
);

-- ----------------------------------------------------------------------------
-- 5. Приклад свідомої денормалізації (кешування/зведена таблиця звітів)
-- та синхронізація узгодженості через тригер
-- ----------------------------------------------------------------------------

CREATE TABLE course_enrollment_summary (
    course_id INT PRIMARY KEY,
    enrollments_count INT NOT NULL DEFAULT 0 CHECK (enrollments_count >= 0),
    avg_grade NUMERIC(5, 2),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Тестові дані для 4НФ
INSERT INTO specialists (full_name) VALUES
    ('Олексій Коваль'),
    ('Ірина Мороз');

INSERT INTO specialist_skills (specialist_id, skill_name) VALUES
    (1, 'Backend'),
    (1, 'SQL'),
    (2, 'QA Automation');

INSERT INTO specialist_technologies (specialist_id, technology_name) VALUES
    (1, 'PostgreSQL'),
    (1, 'Python'),
    (2, 'Playwright');

-- Тестові дані для 5НФ-аналізу
INSERT INTO project_types (project_type_code) VALUES
    ('FINTECH'),
    ('ECOMMERCE');

INSERT INTO specialist_tech_project_assignments (specialist_id, technology_name, project_type_code) VALUES
    (1, 'PostgreSQL', 'FINTECH'),
    (1, 'Python', 'ECOMMERCE');
