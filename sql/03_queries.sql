
/* SQL запросы */

/*
1.  Число студентов на каждом курсе, показываем только курсы c ненулевым количеством студентов
Такая информация полезна для руководителей. С ее помощью можно понимать, что пользуется спросом, а что нет.
Кроме того, отталкиваясь от этой информации можно распределять нагрузку преподавателей (руководство понимает,
где нужно больше преподавателей, а где меньше).
*/

SELECT c.title AS "Курс",
COUNT(e.student_id) AS "Студентов"
FROM course c
JOIN student_course e USING (course_id)
GROUP BY c.title
HAVING COUNT(*) > 0
ORDER BY 2 DESC;

/*
2.  мин/макс/сред баллы по каждому тесту.
Полезно для преподавателя, чтобы понять, что у студентов есть пробелы по тесту, или наоборот, что можно спокойно двигаться дальше.
*/
SELECT t.title AS "Тест",
       MIN(tr.grade) AS "Мин",
       MAX(tr.grade) AS "Макс",
       ROUND(AVG(tr.grade),2) AS "Средний"
FROM test t
LEFT JOIN test_result tr USING (test_id)
GROUP BY t.title
ORDER BY 2 DESC NULLS LAST;

/*
3.  Курсы, в которых нет ни одного задания.
Полезно, чтобы администратор мог удалять "пустые" курсы, которые не нужны.
*/
SELECT course_id, title
FROM course
EXCEPT
SELECT DISTINCT c.course_id, c.title
FROM course c
JOIN course_topic ct USING (course_id)
JOIN task t USING (topic_id)
ORDER BY title;

/*
4.  Список преподавателей и количества курсов, которые они ведут.
Помогает понять, кто из преподавателей наиболее загружен (ведёт много курсов),
и при необходимости перераспределить нагрузку.
*/
SELECT
  t.teacher_id,
  t.full_name               AS teacher_name,
  t.email                   AS teacher_email,
  COUNT(tc.course_id)       AS courses_count
FROM teacher t
LEFT JOIN teacher_course tc
  ON t.teacher_id = tc.teacher_id
GROUP BY t.teacher_id, t.full_name, t.email
HAVING COUNT(tc.course_id) > 0
ORDER BY courses_count DESC;

/* 5.
Список студентов, не сдавших конкретное задание, среди тех, кто на него был зачислен (в данном примере задание с id = 6)
Во-первых, мы считаем, что можно здесь искать по id, поскольку предполагается, что в интерфейсе это будет располагаться
по ссылке на статистике на конкретное задание, на которое уже известен id. И тогда запрос от бэкэнда может просто подставить
нужный id.
А необходимо это для того, чтобы у преподавателя была возможность связаться со студентом и узнать причину невыполнения.
Ну или просто для статистики
*/
SELECT
    sc.student_id,
      s.full_name AS student_name,
      s.email AS student_email,
      sc.course_id,
  c.title AS course_title
FROM task t
JOIN course_topic ct
ON t.topic_id = ct.topic_id
JOIN course c
ON ct.course_id = c.course_id
JOIN student_course sc
ON sc.course_id = c.course_id
JOIN student s
ON sc.student_id = s.student_id
LEFT JOIN submission sub
ON sub.task_id = t.task_id AND sub.student_id = sc.student_id
WHERE t.task_id = 6 AND sub.submission_id IS NULL
ORDER BY s.full_name;

/*
6.  Все email-адреса преподавателей, сгруппированные по факультетам
Это удобно для создания массовых почтовых рассылок преподавателям разных факультетов
*/
SELECT
    f.name AS faculty,
    t.email AS teacher_email
FROM teacher t
JOIN faculty f
      ON t.faculty_id = f.faculty_id
ORDER BY f.name, t.email;

/*
7.  Полные тёзки между студентами и преподавателями
*/

SELECT DISTINCT st.full_name
FROM student st
INNER JOIN teacher tc USING (full_name)
ORDER BY st.full_name;

/*
8.  Список тем и их заданий
Позволяет преподавателю/студенту быстро получить список всех заданий конкретного курса.
В данном примере мы выводим для курса "Базы данных"
*/
SELECT
      ct.topic_id,
      ct.title AS "Тема",
      t.task_id,
    t.title AS "Название задания"
FROM course c
JOIN course_topic ct ON c.course_id = ct.course_id
JOIN task t ON ct.topic_id = t.topic_id
WHERE c.title = 'Базы данных'
ORDER BY ct.topic_id, t.task_id;

/*
9.  Сколько курсов ведёт преподаватель и является ли он деканом.
Этот запрос удобен для мониторинга нагрузки преподавателей. Если преподаватель является деканом,
то у него нагрузка повышенная из-за административных работ, соответственно его норма количества курсов
должна быть меньше.demo
*/
SELECT t.full_name AS "Преподаватель",
    COUNT(tc.course_id) AS "Курсов",
    CASE WHEN fh.teacher_id IS NOT NULL
        THEN 'Декан'
        ELSE 'Преподаватель'
    END AS "Статус"
FROM teacher t
LEFT JOIN teacher_course tc ON tc.teacher_id = t.teacher_id
LEFT JOIN faculty_head fh ON fh.teacher_id = t.teacher_id
GROUP BY t.full_name, fh.teacher_id
ORDER BY 2 DESC;

/*
10. топ-3 студентов по среднему norm_grade в каждом курсе.
Удобно для выявления лучших студентов на разных курсах для например их награждения.
*/
SELECT *
FROM (
    SELECT e.course_id,
    s.student_id,
    s.full_name,
    ROUND(AVG(sub.norm_grade),1) AS avg_norm,
    RANK() OVER (PARTITION BY e.course_id
                 ORDER BY AVG(sub.norm_grade) DESC) rnk
    FROM student_course e
    JOIN student s USING (student_id)
    JOIN submission sub USING (student_id)
    WHERE sub.norm_grade IS NOT NULL
    GROUP BY e.course_id, s.student_id, s.full_name
)
WHERE rnk <= 3
ORDER BY course_id, rnk;

/*
Нормировать norm_grade всех студентов по фактическому максимуму внутри каждого теста.
Это очень полезно, когда нет студента, получившего максимальный балл, и нужно сдвинуть
чтобы распределение было больше похоже на нормальное (ну или какое-то, какое преподавателю
кажется правильным).
*/

--здесь ищем максимум за тест
WITH max_per_test AS (
    SELECT test_id,
      MAX(grade) AS max_g
    FROM test_result
    WHERE grade IS NOT NULL
    GROUP BY test_id
)
-- здесь нормируем все результаты
UPDATE test_result tr
SET norm_grade =
    CASE
        WHEN mp.max_g IS NULL OR mp.max_g = 0
            THEN NULL
           ELSE ROUND(tr.grade * 10.0 / mp.max_g)::INT
    END
FROM max_per_test mp
WHERE mp.test_id = tr.test_id;

/*
12. Категоризация курсов по credits.
Администрации удобно отслеживать количество различных курсов в университете в зависимости от их веса.
*/
SELECT CASE
    WHEN credits >= 6 THEN 'Большие (>=6)'
    WHEN credits <6 and credits > 3 THEN 'Средние (>3 & <6)'
    ELSE 'Малые (<=3)'
    END AS категория,
    COUNT(*) AS курсов
FROM   course
GROUP  BY категория
ORDER  BY курсов DESC;

/*
13. Cколько курсов на факультете и средний кредит
Таким образом можно делать отчёт: средняя трудоёмкость дисциплин, нагрузка на факультеты.
*/
SELECT f.name,
    stat.courses_cnt,
    stat.avg_cred
FROM faculty f
JOIN (SELECT faculty_id,
    COUNT(*) AS courses_cnt,
    ROUND(AVG(credits),2) AS avg_cred
    FROM course
    GROUP BY faculty_id) stat USING (faculty_id)
ORDER  BY courses_cnt DESC;

/*
14.  Статистика: min/avg/max norm_grade по каждому факультету.
Администрации удобно сравнивать факльтетыы по успеваемости, в случае слишком высоких / низких оценок
принять необходимые меры.
*/
SELECT f.name AS faculty,
    MIN(sub.norm_grade) AS min_norm,
    ROUND(AVG(sub.norm_grade),1) AS avg_norm,
    MAX(sub.norm_grade) AS max_norm
FROM faculty f
left JOIN course c USING (faculty_id)
left JOIN course_topic ct USING (course_id)
left JOIN task t USING (topic_id)
left JOIN submission sub USING (task_id)
GROUP BY f.name
ORDER BY avg_norm DESC;

/*
15. Норм_grade = grade там, где norm_grade ещё null.
Это необходимое действие перед тем, как выставлять финальные оценки, так как итоговая оценка зависит
именно от нормированной оценки, а они не всегда могут проставляться, например из-за отсутствия нормировки.
*/
UPDATE submission
SET norm_grade = grade
WHERE norm_grade IS NULL;

/*
16. Задания которые никто не сдал
*/
SELECT task_id, title
FROM task
EXCEPT
SELECT DISTINCT task_id, title
FROM task t
JOIN submission s USING (task_id);

/*
17. Удаляем файлы, загруженные до определенной даты (здесь 01.01.2025), которые не привязаны к submission.
Нужно для освобождения памяти серверов.
*/

DELETE FROM file_resource
WHERE uploaded_at < '2025-01-01' AND file_id NOT IN (
    SELECT file_id FROM task_file
    UNION
    SELECT file_id FROM submission_file
  );

/*
18. Обновляем ФИО и почту студента, по старой почте (так как она уникальна по условию).
Студенты могут менять фио, и соответственно хорошо было бы поменять им почту, поэтому 
удобно для администрирования
*/
UPDATE student
SET email = 'a.kuznetsova_updated@edu.hse.ru',
    full_name = 'Кузнецова Анна Сергеевна'
WHERE email = 'old.email@example.com';
