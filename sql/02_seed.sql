/*
Заполняем таблицы данными
*/

-- Факультеты
INSERT INTO faculty VALUES
 (DEFAULT,'Факультет компьютерных наук','+7-495-000-0101'),
 (DEFAULT,'Факультет экономических наук','+7-495-000-0102'),
 (DEFAULT,'Факультет математики','+7-495-000-0103'),
 (DEFAULT,'Высшая школа бизнеса','+7-495-000-0104'),
 (DEFAULT,'Факультет гуманитарных наук','+7-495-000-0105'),
 (DEFAULT,'Факультет права','+7-495-000-0106');

-- Преподаватели
INSERT INTO teacher VALUES
 (DEFAULT,1,'Иванов Иван Иванович','i.ivanov@hse.ru','Профессор','2015-09-01',NULL),
 (DEFAULT,1,'Петров Пётр Петрович','p.petrov@hse.ru','Ассистент','2018-02-15',1),
 (DEFAULT,3,'Сидорова Мария Алексеевна','m.sidorova@hse.ru','Профессор','2012-09-01',1),
 (DEFAULT,3,'Смирнов Алексей Викторович','a.smirnov@hse.ru','Доцент','2016-02-10',3),
 (DEFAULT,2,'Фёдорова Елена Сергеевна','e.fedorova@hse.ru','Профессор','2010-01-20',NULL),
 (DEFAULT,4,'Васильев Николай Николаевич','n.vasilyev@hse.ru','Профессор','2011-05-01',NULL),
 (DEFAULT,5,'Громова Ольга Дмитриевна','o.gromova@hse.ru','Доцент','2017-09-10',NULL),
 (DEFAULT,6,'Ковалёв Юрий Павлович','y.kovalev@hse.ru','Профессор','2014-03-01',NULL);

-- Деканы
INSERT INTO faculty_head VALUES
 (1,1,'2024-10-01',NULL),
 (2,5,'2023-04-15',NULL),
 (3,3,'2022-01-10',NULL),
 (4,6,'2020-09-01',NULL),
 (5,7,'2021-02-20',NULL),
 (6,8,'2024-12-01',NULL);

-- Студенты
INSERT INTO student VALUES
 (DEFAULT,'Кузнецова Анна Сергеевна','a.kuznetsova@edu.hse.ru','2004-04-01',2022),
 (DEFAULT,'Морозов Борис Олегович','b.morozov@edu.hse.ru','2003-08-15',2021),
 (DEFAULT,'Павлова Дарья Игоревна','d.pavlova@edu.hse.ru','2004-12-30',2022),
 (DEFAULT,'Семенов Дмитрий Андреевич','d.semenov@edu.hse.ru','2002-05-07',2020),
 (DEFAULT,'Иванов Иван Иванович','i.ivanov@edu.hse.ru','2001-11-11',2019),
 (DEFAULT,'Никитин Роман Евгеньевич','r.nikitin@edu.hse.ru','2003-03-03',2021);

-- Курсы
INSERT INTO course VALUES
 (DEFAULT,1,'Базы данных',6),
 (DEFAULT,1,'Алгоритмы и структуры данных',6),
 (DEFAULT,3,'Математический анализ',5),
 (DEFAULT,3,'Классическая механика',5),
 (DEFAULT,2,'Микроэкономика',5),
 (DEFAULT,1,'Компьютерные сети',5);

-- Связь «преподаватель–курс»
INSERT INTO teacher_course VALUES
 (1,1,'лектор'), (2,1,'ассистент'),
 (1,2,'лектор'),
 (3,3,'лектор'),
 (4,4,'лектор'),
 (5,5,'лектор'),
 (2,6,'ассистент'), (1,6,'лектор');

-- Темы внутри курса
INSERT INTO course_topic VALUES
 (DEFAULT,1,'Реляционная модель',1),
 (DEFAULT,1,'Нормализация',2),
 (DEFAULT,2,'Быстрая сортировка',1),
 (DEFAULT,3,'Векторные пространства',1),
 (DEFAULT,4,'Динамика Ньютона',1),
 (DEFAULT,1,'Транзакции и журналирование',3);

-- Задания внутри темы
INSERT INTO task VALUES
 (DEFAULT,1,'ER-диаграмма','Постройте ER-диаграмму','2025-06-15 23:59',100,0.20),
 (DEFAULT,2,'4НФ','Разбейте таблицы по 4НФ','2025-06-20 23:59',100,0.20),
 (DEFAULT,3,'Quicksort','Напишите Quicksort на C++','2025-06-22 23:59',100,0.25),
 (DEFAULT,4,'Ассоциативность','Докажите (AB)C=A(BC)','2025-06-25 23:59',100,0.15),
 (DEFAULT,5,'Траектория мяча','Рассчитайте параметры полёта','2025-06-18 23:59',100,0.20),
 (DEFAULT,6,'ACID-анализ','Разберите сценарии ACID','2025-06-28 23:59',100,0.20);

-- Каталог файлов, загружаемых студентами и преподавателями
INSERT INTO file_resource VALUES
 (DEFAULT,'course1/syllabus.pdf','syllabus.pdf','application/pdf','2025-05-01 10:00',1,NULL),
 (DEFAULT,'course1/lecture1.pdf','lecture1.pdf','application/pdf','2025-05-02 10:00',1,NULL),
 (DEFAULT,'task1/anna.docx','anna.docx','application/vnd.openxmlformats-officedocument.wordprocessingml.document','2025-06-10 20:00',NULL,1),
 (DEFAULT,'task1/boris.docx','boris.docx','application/vnd.openxmlformats-officedocument.wordprocessingml.document','2025-06-11 19:00',NULL,2),
 (DEFAULT,'task2/darya.docx','darya.docx','application/vnd.openxmlformats-officedocument.wordprocessingml.document','2025-06-17 18:00',NULL,3),
 (DEFAULT,'task3/darya_qsort.zip','darya_qsort.zip','application/zip','2025-06-20 20:00',NULL,3),
 (DEFAULT,'task5/vika.xlsx','vika.xlsx','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','2025-06-16 22:30',NULL,5),
 (DEFAULT,'task6/boris_acid.pdf','boris_acid.pdf','application/pdf','2025-06-26 18:40',NULL,2);

-- Связь "файл–задание"
INSERT INTO task_file VALUES
 (1,1),
 (1,2),
 (2,2),
 (3,1),
 (4,2),
 (6,8);

-- Связь "курс-студент"
INSERT INTO student_course VALUES
 (1,1,'2025-04-10',NULL),
 (2,1,'2025-04-11',NULL),
 (3,2,'2025-04-12',NULL),
 (4,3,'2025-04-13',NULL),
 (5,4,'2025-04-14',NULL),
 (6,6,'2025-04-15',NULL);

-- Отправка решений задания
INSERT INTO submission VALUES
 (DEFAULT,1,1,'2025-06-12 21:00',8.8,8.8,'Хорошая работа'),
 (DEFAULT,1,2,'2025-06-12 22:00',9.2,9.2,'Отлично'),
 (DEFAULT,3,3,'2025-06-21 12:00',8.5,8.5,'OK'),
 (DEFAULT,4,4,'2025-06-24 20:00',7.8,7.8,'Проверьте выводы'),
 (DEFAULT,5,5,'2025-06-17 23:00',9.0,9.0,'Точно'),
 (DEFAULT,6,2,'2025-06-26 18:45',9.4,9.4,'Хороший анализ');

-- Связь "Файл–ответ"
INSERT INTO submission_file VALUES
 (1,3),
 (2,4),
 (3,5),
 (3,6),
 (5,7),
 (6,8);

-- Тесты
INSERT INTO test VALUES
 (DEFAULT,1,'Тест по базам данных',0.30,30),
 (DEFAULT,2,'Тест по алгоритмам',0.25,25),
 (DEFAULT,3,'Тест по анализу',0.25,20),
 (DEFAULT,4,'Мини-тест по механике',0.20,15),
 (DEFAULT,5,'Тест по микроэкономике',0.30,20),
 (DEFAULT,1,'Контрольная по транзакциям',0.25,20);

-- Вопросы в тестах
INSERT INTO test_question VALUES
 (1,1,'M','Какая НФ устраняет мультизначные зависимости?',2),
 (2,1,'O','Чем отличается первичный ключ от кандидатного?',3),
 (3,2,'S','Алгоритм со средней сложностью O(nlogn)?',2),
 (4,3,'M','Ранг матрицы - это?',2),
 (5,4,'O','Сформулируйте второй закон Ньютона',2),
 (6,6,'S','Что означает свойство «D» в ACID?',2);

-- Варианты ответа в вопросе
INSERT INTO question_option VALUES
 (DEFAULT,1,'Четвёртая нормальная форма',TRUE),
 (DEFAULT,1,'Третья нормальная форма',FALSE),
 (DEFAULT,1,'НФ Бойса-Кодда',FALSE),
 (DEFAULT,3,'Quicksort',TRUE),
 (DEFAULT,3,'Bubble sort',FALSE),
 (DEFAULT,3,'Selection sort',FALSE),
 (DEFAULT,4,'Максимальное число линейно независимых строк/столбцов',TRUE),
 (DEFAULT,4,'Определитель матрицы',FALSE),
 (DEFAULT,4,'След матрицы',FALSE),
 (DEFAULT,6,'Устойчивость (Durability)',TRUE),
 (DEFAULT,6,'Изолированность (Isolation)',FALSE);

-- Связь "Студент-вопрос-выбранный вариант ответа" (для одиночного выбора (S) и множественного выбора (M))
INSERT INTO student_answer_option (student_id,question_id,option_id) VALUES
 (1,1,2), -- Анна, задание 1: неверно
 (2,1,2), -- Борис, задание 1: неверно
 (3,1,1), -- Дарья, задание 1: верно
 (3,1,2), -- Дарья, задание 1: неверно
 (3,3,4), -- Дарья, задание 3: одиночный вариант верно
 (2,6,10), -- Борис, задание 6: верно
 (2,6,11), -- Борис, задание 6: неверно
 (6,1,2); -- Роман, задание 1: неверно

-- Связь "студент-вопрос" (для открытого вопроса)
INSERT INTO student_answer_open (student_id, question_id, answer_text, grade_open) VALUES
  (1,2,'Первичный — выбранный кандидатный ключ',3),
  (4,5,'F = ma',2),
  (5,5,'Сила равна произведению массы на ускорение',2),
  (6,2,'PK выбирается из кандидатных',1),
  (2,2,'PK уникален и не нулл',3),
  (3,5,'Второй закон: F=ma',2);

-- Результат теста
INSERT INTO test_result VALUES
 (1,1,1,6,10),
 (1,2,1,6,10),
 (2,3,1,2,2),
 (4,4,1,2,2),
 (3,5,1,0,0),
 (2,2,2,8,8);