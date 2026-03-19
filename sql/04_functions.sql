
/*
Оконные функции
*/

/*
1.  Ранг студента по баллу внутри каждого задания.
Так студентам удобно сравнивать свои показатели с показателями однокурсников, делать выводы
о необходимости учиться больше
*/
SELECT task_id, student_id, grade,
    RANK() OVER (PARTITION BY task_id ORDER BY grade DESC) AS task_rank
FROM submission
WHERE grade IS NOT NULL
ORDER BY task_id, task_rank;

/*
2. Рейтинг студентов по финальным оценкам в каждом курсе.
Так студентам удобно сравнивать свои показатели с показателями однокурсников, возможен отбор
на ассистентство на следующий год.
*/

/*  
Пример использования
*/

UPDATE student_course
SET final_grade = 8
WHERE student_id = 1 AND course_id = 1;

UPDATE student_course
SET final_grade = 9
WHERE student_id = 2 AND course_id = 1;

UPDATE student_course
SET final_grade = 7
WHERE student_id = 3 AND course_id = 2;

UPDATE student_course
SET final_grade = 8
WHERE student_id = 4 AND course_id = 3;

SELECT sc.course_id,
    c.title AS course_title,
    sc.student_id,
    s.full_name AS student_name,
      sc.final_grade,
      RANK() OVER (
    PARTITION BY sc.course_id
    ORDER BY sc.final_grade DESC
      ) AS course_rank
FROM student_course sc
JOIN student s
ON sc.student_id = s.student_id
JOIN course c
ON sc.course_id = c.course_id
WHERE sc.final_grade IS NOT NULL
ORDER BY sc.course_id, course_rank;

/*
3.  Кумулятивное количество файлов, загруженных всеми пользователями по дням.
Администратор следит за количеством загрузок по дням, и на основании этих данных принимает решение
о необходимости расширения дискового пространства серверов.
*/
SELECT day,
    daily_cnt as Uploaded_on_date,
    SUM(daily_cnt) OVER (ORDER BY day) AS Cumulative_uploaded
FROM (
       SELECT uploaded_at::date AS day,
    COUNT(*) AS daily_cnt
    FROM file_resource
    GROUP BY uploaded_at::date
)
ORDER BY day;

/*
4. Для каждого курса выводим список студентов с их почтами и общим числом зачисленных.
Удобно для преподавателя: он смотрит на количество студентов, с которыми ему надо работать,
может быстро получить все почты для рассылки информации по курсу.
*/
SELECT sc.course_id,
      c.title AS course_title,
    sc.student_id,
      s.full_name AS student_name,
    s.email AS student_email,
      COUNT(sc.student_id) OVER (
    PARTITION BY sc.course_id
      ) AS total_students_in_course
FROM student_course sc
JOIN student s
ON sc.student_id = s.student_id
JOIN course c
ON sc.course_id = c.course_id
ORDER BY sc.course_id, sc.student_id;

-- Создадим функцию, которая будет считать оценку студента за тест
CREATE OR REPLACE FUNCTION calc_test_grade(
    p_student INT,
    p_test INT
)
-- возвращаем оценку за тест по шкале от 0 до 10
RETURNS TABLE (
    grade10 INT
) LANGUAGE SQL STABLE AS
$$
WITH ans AS (
    SELECT q.question_id,
        q.question_type,
        q.points,

        /* найдем правильные ответы на тестовые вопросы */
        ARRAY(SELECT option_id
            FROM question_option
            WHERE question_id = q.question_id AND is_correct
            ORDER BY option_id
        ) AS good_opts,

        /* найдем что ответил студент в тестовых вопросах */
        ARRAY(SELECT option_id
            FROM student_answer_option sao
            WHERE sao.student_id  = p_student AND sao.question_id = q.question_id
            ORDER BY option_id
        ) AS picked_opts,

        /* оценка студента за открытый вопрос */
        sao.grade_open AS open_grade
    FROM test_question q
      LEFT JOIN student_answer_open sao
    ON sao.student_id  = p_student AND sao.question_id = q.question_id
    WHERE q.test_id = p_test
),
-- в этой части вычисляем, сколько баллов студент заработал за каждый вопрос:
scored AS (SELECT question_id,
        points AS max_points_q, -- сколько весит этот вопрос в баллах
        CASE
               -- если студент в одиночном выборе выбрал правильный вариант получает фулл балл
            WHEN question_type = 'S' AND array_length(picked_opts, 1) = 1 AND picked_opts[1] = good_opts[1]
            THEN points
               -- если студент в множественном выборе выбрал все правильные варианты (и только их) получает фулл балл
            WHEN question_type = 'M' AND picked_opts = good_opts AND picked_opts IS NOT NULL THEN points
               -- если студент в одиночном выборе выбрал правильный вариант получает фулл балл
            WHEN question_type = 'O' AND open_grade IS NOT NULL THEN points
            ELSE 0
        END AS earned_points_q
    FROM ans
)

SELECT
    (SUM(earned_points_q)::numeric / SUM(max_points_q) * 10)::INT
FROM scored;
$$;

-- Пример использования
SELECT * FROM calc_test_grade(1, 1);
