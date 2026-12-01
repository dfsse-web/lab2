Drop Table If Exists New_table;
Drop Table If Exists Work_schedules;
Drop Table If Exists Post_offices;
Create Table Post_offices (
Post_office_ID SERIAL PRIMARY KEY,
Address VARCHAR(100) NOT NULL,
City VARCHAR(50) NOT NULL,
District VARCHAR(50) NOT NULL,
Postal_index VARCHAR(6) NOT NULL,
Phone VARCHAR(20) NOT NULL
);
Create Table Work_schedules (
Post_office_ID INT NOT NULL,
Department_ID INT NOT NULL,
Day_of_week VARCHAR(12) NOT NULL,
Work_start_time TIME NOT NULL,
Work_end_time TIME NOT NULL,
Break_start_time TIME,
Break_end_time TIME,
PRIMARY KEY (Post_office_ID, Department_ID, Day_of_week),
FOREIGN KEY (Post_office_ID) REFERENCES Post_offices(Post_office_ID)
ON UPDATE CASCADE
ON DELETE CASCADE
);
Insert Into Post_offices
(Address, City, District, Postal_index, Phone)
Values
('ул. Ленина, 15', 'Москва', 'Центральный', '101000', '+7 (495) 123-45-01'),
('пр. Мира, 42', 'Москва', 'Северный', '129090', '+7 (495) 123-45-02'),
('ул. Гагарина, 7', 'Санкт-Петербург', 'Невский', '191002', '+7 (812) 234-56-
03'),
('Невский пр., 100', 'Санкт-Петербург', 'Центральный', '191025', '+7 (812) 234-
56-04'),
('ул. Советская, 21', 'Казань', 'Вахитовский', '420111', '+7 (843) 345-67-05'),
('ул. Баумана, 33', 'Казань', 'Кировский', '420066', '+7 (843) 345-67-06'),
('ул. Кирова, 5', 'Самара', 'Ленинский', '443010', '+7 (846) 456-78-07'),
('ул. Пушкина, 12', 'Екатеринбург', 'Верх-Исетский', '620014', '+7 (343) 567-89-
08'),
('ул. Мира, 3', 'Новосибирск', 'Центральный', '630099', '+7 (383) 678-90-09'),
('ул. Садовая, 18', 'Тверь', 'Заволжский', '170100', '+7 (4822) 78-90-10'),

('ул. Тестовая, 1', 'Москва', 'Басманный', '150001', '+7 (495) 123-45-11');
Insert Into Work_schedules
(Post_office_ID, Department_ID, Day_of_week, Work_start_time, Work_end_time,
Break_start_time, Break_end_time)
Values
(1, 1, 'Понедельник', '08:00', '20:00', '14:00', '15:00'),
(1, 1, 'Вторник', '08:00', '20:00', '14:00', '15:00'),
(1, 2, 'Понедельник', '09:00', '18:00', '13:00', '14:00'),
(2, 1, 'Среда', '08:00', '19:00', '13:00', '14:00'),
(3, 1, 'Четверг', '09:00', '18:00', '13:00', '14:00'),
(3, 3, 'Пятница', '09:00', '17:00', NULL, NULL),
(4, 1, 'Суббота', '09:00', '15:00', NULL, NULL),
(5, 2, 'Понедельник', '08:30', '18:30', '12:30', '13:30'),
(6, 1, 'Вторник', '08:00', '20:00', '14:00', '15:00'),
(7, 1, 'Среда', '09:00', '18:00', '13:00', '14:00'),
(8, 4, 'Воскресенье', '10:00', '15:00', NULL, NULL),
(9, 1, 'Пятница', '08:00', '19:00', '13:00', '14:00'),
(11, 1, 'Суббота', '08:00', '16:00', NULL, NULL);


-- 2.1 Выбрать все почтовые отделения с индексом, начинающимся на 150,
-- находящиеся в Москве
Select *
From Post_offices
Where Postal_index Like '150%'
And City = 'Москва';
-- 2.2 Выбрать все отделы, работающие без перерыва в промежутке с 12:00 до 14:00
Select Post_office_ID, Department_ID, Day_of_week, Work_start_time,
Work_end_time, Break_start_time, Break_end_time
From Work_schedules
Where Work_start_time <= '12:00'
And Work_end_time >= '14:00'
And (Break_start_time Is Null
Or Break_start_time >= '14:00'
Or Break_end_time <= '12:00');
-- 2.3 Создать таблицу, содержащую данные 2 запроса с указанием почтовых отделений и индексов
Select w.Post_office_ID, p.Address, p.Postal_index, w.Department_ID,
w.Day_of_week,
w.Work_start_time, w.Work_end_time, w.Break_start_time, w.Break_end_time
Into New_table
From Work_schedules w
Join Post_offices p On p.Post_office_ID = w.Post_office_ID
Where w.Work_start_time <= '12:00'
And w.Work_end_time >= '14:00'
And (w.Break_start_time Is Null
Or w.Break_start_time >= '14:00'

Or w.Break_end_time <= '12:00');
-- 2.4 Добавить в созданную таблицу отделы, работающие только по чётным дням недел
Insert Into New_table
Select w.Post_office_ID, p.Address, p.Postal_index, w.Department_ID,
w.Day_of_week,
w.Work_start_time, w.Work_end_time, w.Break_start_time, w.Break_end_time
From Work_schedules w
Join Post_offices p On p.Post_office_ID = w.Post_office_ID
Where w.Day_of_week In ('Вторник', 'Четверг', 'Суббота')
And Not Exists (Select 1
From Work_schedules x
Where x.Post_office_ID = w.Post_office_ID
And x.Department_ID = w.Department_ID
And x.Day_of_week Not In ('Вторник', 'Четверг', 'Суббота'))
And Not Exists (Select 1
From New_table n
Where n.Post_office_ID = w.Post_office_ID
And n.Department_ID = w.Department_ID
And n.Day_of_week = w.Day_of_week);
-- 2.5 В созданной таблице для всех отделов, начинающих работу до 10 утра
Update New_table
Set Break_end_time = Break_end_time + Interval '1 hour'
Where Work_start_time < '10:00'
And Break_end_time Is Not Null;
-- 2.6 Удалить из созданной таблицы все отделы, индекс которых больше 6 цифр
Delete From New_table
Where Length(Postal_index) > 6;
-- 2.7 Посчитать, сколько отделов работает по выходным на каждом из отделений
Select Post_office_ID, Count(Distinct Department_ID) As Weekend_departments
From Work_schedules
Where Day_of_week In ('Суббота', 'Воскресенье')
Group By Post_office_ID
Order By Post_office_ID;