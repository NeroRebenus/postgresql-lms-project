
/* ________________________________________________________ */

-- Создадим функцию, которая будет считать все оценки за тест, и выводить также нормированную

CREATE OR REPLACE FUNCTION normalize_test_scores(
    p_test INT
)
RETURNS TABLE (
    student_id INT,
    grade_10 NUMERIC(5,2),
    max_grade_10 NUMERIC(5,2),
    normalized NUMERIC(5,2)g
) LANGUAGE SQL STABLE AS
$$
WITH participants AS (
    -- Все студенты, давшие хоть один ответ на вопросы теста
    SELECT DISTINCT sao.student_id
    FROM student_answer_option sao
    JOIN test_question q ON sao.question_id = q.question_id
    WHERE q.test_id = p_test
    UNION
    SELECT DISTINCT saoo.student_id
    FROM student_answer_open saoo
    JOIN test_question q ON saoo.question_id = q.question_id
    WHERE q.test_id = p_test
    -- так как две сущности - с открытыми вопросами и выборочными, то приходится вот так объединять
),
scores AS (
    -- для каждого участника вычисляем его оценку
    SELECT p.student_id,
        (calc_test_grade(p.student_id, p_test)) AS grade_10
    FROM participants p
),
max_score AS (
    -- находим максимальную 10-балльную оценку среди всех участников
    SELECT MAX(grade_10) AS max_grade_10
    FROM scores
)
-- делим каждую оценку на этот максимум
SELECT
    s.student_id,
    s.grade_10,
    m.max_grade_10,
    CASE
        WHEN m.max_grade_10 = 0 THEN 0
        ELSE ROUND( (s.grade_10::numeric / m.max_grade_10) * 10, 2 )
    END AS normalized
FROM scores s
CROSS JOIN max_score m
ORDER BY s.student_id;
$$;

-- Проверим что работает
SELECT *
FROM normalize_test_scores(1);

/* ________________________________________________________ */


-- Создадим функцию, которая обновляет результаты теста для всех студентов (в test_results) 
-- в процессе написания столкнулись с проблемой, что в LANGUAGE SQL нельзя изменять таблицы
-- пришлось переписать на pgsql
-- Если p_mode = 0, то norm_grade = grade; иначе используем нормированное значение из normalize_test_scores.

CREATE OR REPLACE FUNCTION refresh_test_results(p_test INT, p_mode INT)
RETURNS VOID AS
$$
DECLARE
    rec RECORD;
    v_norm NUMERIC(5,2);
BEGIN
    
--Для каждого студента, возвращённого normalize_test_scores(p_test),
--получаем сырой балл и нормированную оценку из предыдущей функции

	FOR rec IN
        SELECT student_id, grade_10 AS grade, normalized AS norm_grade
        FROM normalize_test_scores(p_test)
    LOOP
    	v_norm := CASE
        			WHEN p_mode = 0 THEN rec.grade::NUMERIC(5,2)
                    ELSE rec.norm_grade
                  END;
        -- Вставляем или обновляем запись в test_result
        INSERT INTO test_result(test_id, student_id, attempt_no, grade, norm_grade)
        VALUES (p_test,
            rec.student_id,
            1,
            rec.grade,
            v_norm)
        ON CONFLICT (test_id, student_id, attempt_no)
        DO UPDATE SET grade = EXCLUDED.grade,
        norm_grade = EXCLUDED.norm_grade;
    END LOOP;
END;
$$
LANGUAGE plpgsql;



-- Проверим что работает. Выведем значения до обновления и после (с нормировкой)

SELECT
    test_id,
    student_id,
    attempt_no,
    grade,
    norm_grade
FROM test_result
WHERE test_id = 1
ORDER BY student_id;

SELECT refresh_test_results(1, 1);

SELECT
    test_id,
    student_id,
    attempt_no,
    grade,
    norm_grade
FROM test_result
WHERE test_id = 1
ORDER BY student_id;



CREATE OR REPLACE FUNCTION upd_submission_cumulative_grade()
RETURNS TRIGGER AS $$
DECLARE
    v_weight NUMERIC;
    v_course INT;
BEGIN
    SELECT t.weight_coef, ct.course_id
    INTO v_weight, v_course
    FROM task t
    JOIN course_topic ct USING (topic_id)
       WHERE t.task_id = COALESCE(NEW.task_id, OLD.task_id);

    -- Если INSERT, то просто прибавляем
    IF TG_OP = 'INSERT' THEN
        UPDATE student_course
        SET cumulative_grade = cumulative_grade + NEW.grade * v_weight
        WHERE student_id = NEW.student_id AND course_id  = v_course;
        RETURN NEW;
    END IF;

    -- Если UPDATE, то прибавляем разницу
    IF TG_OP = 'UPDATE' THEN
        UPDATE student_course
        SET cumulative_grade = cumulative_grade + (NEW.grade - OLD.grade) * v_weight
        WHERE student_id = NEW.student_id AND course_id  = v_course;
        RETURN NEW;
    END IF;

    -- Если DELETE, то просто вычитаем
    IF TG_OP = 'DELETE' THEN
        UPDATE student_course
        SET cumulative_grade = cumulative_grade - OLD.grade * v_weight
        WHERE student_id = OLD.student_id AND course_id = v_course;
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_upd_submission_cumulative_grade ON submission;
CREATE TRIGGER trg_upd_submission_cumulative_grade
AFTER INSERT OR UPDATE OF grade or DELETE ON submission
FOR EACH ROW
EXECUTE FUNCTION upd_submission_cumulative_grade();

-- Протестируем

-- сброс cumulative_grade
UPDATE student_course
SET cumulative_grade = 0
WHERE student_id = 1 AND course_id = 1;

/*
Пример использования
*/
DELETE FROM submission
WHERE task_id = 2 AND student_id = 1;

/*
новая посылка, оценка 10 за нее с весом 20%
*/
INSERT INTO submission (task_id, student_id, grade)
VALUES (2, 1, 10.0);

SELECT cumulative_grade
FROM student_course
WHERE student_id = 1 AND course_id = 1;

/*
удаляем посылку
*/
DELETE FROM submission
WHERE  task_id = 2 AND student_id = 1;

SELECT cumulative_grade
FROM student_course
WHERE student_id = 1 AND course_id = 1;

/*
--Обновление накопленной оценки при изменении балла за тест:
*/

CREATE OR REPLACE FUNCTION upd_test_cumulative_grade()
RETURNS TRIGGER AS
$$
DECLARE
    v_weight NUMERIC(3,2);
    v_course INT;
    v_old NUMERIC(5,2) := 0;
    v_new NUMERIC(5,2) := 0; 
    v_delta NUMERIC(7,3); 
BEGIN
    -- вес теста и его курс
    SELECT t.weight_coef, t.course_id
    INTO v_weight, v_course
    FROM test t
    WHERE t.test_id = COALESCE(NEW.test_id, OLD.test_id);
    -- «было / стало»
    IF TG_OP <> 'INSERT' THEN
        v_old := COALESCE(OLD.norm_grade, 0);
    END IF;
    IF TG_OP <> 'DELETE' THEN
        v_new := COALESCE(NEW.norm_grade, 0);
    END IF;
    v_delta := (v_new - v_old) * v_weight;
    -- корректируем cumulative_grade
    UPDATE student_course
    SET cumulative_grade = ROUND(cumulative_grade + v_delta, 2)
    WHERE student_id = COALESCE(NEW.student_id, OLD.student_id) AND course_id  = v_course;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


DROP TRIGGER IF EXISTS trg_upd_cumulative_grade ON test_result;

CREATE TRIGGER trg_upd_test_cumulative_grade
AFTER INSERT OR UPDATE OR DELETE ON test_result
FOR EACH ROW
EXECUTE FUNCTION upd_test_cumulative_grade();

-- Протестируем

-- Вставим новый test_result

-- Дарья (student_id = 3) сдаёт тест 2 (вес 0.25) на 7 баллов.
INSERT INTO test_result (test_id, student_id, attempt_no, grade, norm_grade)
VALUES (2, 3, 2, 7, 7);

SELECT 'После INSERT' AS stage,
cumulative_grade
FROM student_course
WHERE student_id = 3 AND course_id = 2;

-- Удалим этот test_result

DELETE FROM test_result
WHERE  test_id    = 2
  AND  student_id = 3
  AND  attempt_no = 2;

SELECT 'После DELETE' AS stage,
cumulative_grade
FROM student_course
WHERE student_id = 3 AND course_id = 2;


