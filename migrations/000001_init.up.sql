-- +goose Up
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE parts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    order_num INT NOT NULL,
    video_url TEXT NOT NULL DEFAULT '',
    description TEXT NOT NULL DEFAULT ''
);

CREATE TABLE topics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    part_id UUID NOT NULL REFERENCES parts(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    video_url TEXT NOT NULL,
    timestamp_seconds INT NOT NULL DEFAULT 0,
    order_num INT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    is_practical BOOLEAN NOT NULL DEFAULT false
);

CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    topic_id UUID NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    order_num INT NOT NULL DEFAULT 0
);

CREATE TABLE user_topic_progress (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    topic_id UUID NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    completed BOOLEAN NOT NULL DEFAULT true,
    completed_at TIMESTAMPTZ,
    PRIMARY KEY (user_id, topic_id)
);

CREATE TABLE user_task_progress (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    completed BOOLEAN NOT NULL DEFAULT true,
    solution_code TEXT,
    completed_at TIMESTAMPTZ,
    PRIMARY KEY (user_id, task_id)
);

CREATE INDEX idx_topics_part_id ON topics(part_id);
CREATE INDEX idx_tasks_topic_id ON tasks(topic_id);
CREATE INDEX idx_user_topic_progress_user ON user_topic_progress(user_id);
CREATE INDEX idx_user_task_progress_user ON user_task_progress(user_id);

-- ===================== SEED DATA =====================

-- Часть 1
INSERT INTO parts (id, title, order_num, video_url, description) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Часть 1 — Основы программирования на Go', 1,
 'https://youtu.be/dpvRDJjUJf8', 'Переменные, циклы, функции, указатели, структуры, слайсы, мапы + учебный проект ToDo list');

-- Часть 2
INSERT INTO parts (id, title, order_num, video_url, description) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Часть 2 — Продвинутый Go и REST API', 2,
 'https://youtu.be/4xST8IWJFZc', 'Интерфейсы, ошибки, горутины, каналы, HTTP, JSON, REST API + проект «Угольная шахта»');

-- Часть 3
INSERT INTO parts (id, title, order_num, video_url, description) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Часть 3 — Backend-технологии', 3,
 'https://youtu.be/MNyNxloZR0k', 'Git, PostgreSQL, миграции, Docker, Makefile, логирование, архитектура');

-- ===== Темы Части 1 =====
INSERT INTO topics (id, part_id, title, video_url, timestamp_seconds, order_num, description, is_practical) VALUES
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Введение', 'https://youtu.be/dpvRDJjUJf8?t=0', 0, 1, 'Введение в курс', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb02', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Настройка рабочего окружения', 'https://youtu.be/dpvRDJjUJf8?t=81', 81, 2, 'Установка Go и настройка IDE', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb03', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Настройка Windows', 'https://youtu.be/dpvRDJjUJf8?t=222', 222, 3, '', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb04', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Настройка MacOS', 'https://youtu.be/dpvRDJjUJf8?t=488', 488, 4, '', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb05', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Настройка Ubuntu', 'https://youtu.be/dpvRDJjUJf8?t=767', 767, 5, '', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb06', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Первая программа', 'https://youtu.be/dpvRDJjUJf8?t=1141', 1141, 6, 'Hello, World!', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb07', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Устройство компьютера', 'https://youtu.be/dpvRDJjUJf8?t=2565', 2565, 7, '', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb08', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Переменные', 'https://youtu.be/dpvRDJjUJf8?t=3907', 3907, 8, 'Типы данных и переменные', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Условные ветвления', 'https://youtu.be/dpvRDJjUJf8?t=9238', 9238, 9, 'if / else / switch', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb10', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Циклы', 'https://youtu.be/dpvRDJjUJf8?t=16727', 16727, 10, 'for, range', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb11', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Функции', 'https://youtu.be/dpvRDJjUJf8?t=21197', 21197, 11, 'Объявление и вызов функций', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb12', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'defer()', 'https://youtu.be/dpvRDJjUJf8?t=25678', 25678, 12, 'Отложенный вызов', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb13', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Указатели', 'https://youtu.be/dpvRDJjUJf8?t=26790', 26790, 13, 'Указатели и ссылки', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb14', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Структуры', 'https://youtu.be/dpvRDJjUJf8?t=29460', 29460, 14, 'struct, методы, композиция', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb15', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Модули и пакеты', 'https://youtu.be/dpvRDJjUJf8?t=32825', 32825, 15, 'go mod, пакеты', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb16', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Массивы / Слайсы / Мапы', 'https://youtu.be/dpvRDJjUJf8?t=35701', 35701, 16, 'Слайсы, мапы, операции', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb17', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Пользовательский ввод', 'https://youtu.be/dpvRDJjUJf8?t=41489', 41489, 17, '', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb18', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Заключение Части 1', 'https://youtu.be/dpvRDJjUJf8?t=42586', 42586, 18, '', false);

-- ===== Темы Части 2 (основные) =====
INSERT INTO topics (id, part_id, title, video_url, timestamp_seconds, order_num, description, is_practical) VALUES
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb20', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Введение Часть 2', 'https://youtu.be/4xST8IWJFZc?t=0', 0, 1, '', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb21', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Интерфейсы', 'https://youtu.be/4xST8IWJFZc?t=84', 84, 2, 'Интерфейсы в Go', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb22', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Обработка ошибок', 'https://youtu.be/4xST8IWJFZc?t=6286', 6286, 3, 'errors, custom errors', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb23', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Паника', 'https://youtu.be/4xST8IWJFZc?t=7671', 7671, 4, 'panic / recover', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb24', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Горутины и каналы', 'https://youtu.be/4xST8IWJFZc?t=8125', 8125, 5, 'goroutines + channels', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb25', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'select {}', 'https://youtu.be/4xST8IWJFZc?t=11425', 11425, 6, 'Конструкция select', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb26', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Контекст', 'https://youtu.be/4xST8IWJFZc?t=14058', 14058, 7, 'context.Context', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb27', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'WaitGroup', 'https://youtu.be/4xST8IWJFZc?t=15550', 15550, 8, 'sync.WaitGroup', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb28', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'Mutex / RWMutex / Race', 'https://youtu.be/4xST8IWJFZc?t=16456', 16456, 9, 'Синхронизация', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb29', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'HTTP и первый сервер', 'https://youtu.be/4xST8IWJFZc?t=22245', 22245, 10, 'net/http', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb30', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'JSON', 'https://youtu.be/4xST8IWJFZc?t=31369', 31369, 11, 'encoding/json', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb31', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'REST API', 'https://youtu.be/4xST8IWJFZc?t=34715', 34715, 12, 'Построение REST API', true);

-- ===== Темы Части 3 (основные) =====
INSERT INTO topics (id, part_id, title, video_url, timestamp_seconds, order_num, description, is_practical) VALUES
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb40', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Git теория и практика', 'https://youtu.be/MNyNxloZR0k?t=154', 154, 1, 'Git с нуля', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Базы данных и PostgreSQL', 'https://youtu.be/MNyNxloZR0k?t=7501', 7501, 2, 'PostgreSQL + pgx', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb42', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Пагинация', 'https://youtu.be/MNyNxloZR0k?t=18471', 18471, 3, '', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb43', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Миграции', 'https://youtu.be/MNyNxloZR0k?t=22778', 22778, 4, 'golang-migrate / goose', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb44', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Переменные окружения + Makefile', 'https://youtu.be/MNyNxloZR0k?t=25634', 25634, 5, '', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb45', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Docker', 'https://youtu.be/MNyNxloZR0k?t=27989', 27989, 6, 'Dockerfile + docker-compose', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb46', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Системные сигналы', 'https://youtu.be/MNyNxloZR0k?t=35362', 35362, 7, 'SIGINT / SIGTERM', false),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb47', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Логирование', 'https://youtu.be/MNyNxloZR0k?t=38579', 38579, 8, 'slog / zap', true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb48', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Архитектура Golang Backend', 'https://youtu.be/MNyNxloZR0k?t=40255', 40255, 9, 'Слоистая архитектура', true);

-- ===================== ДОМАШНИЕ ЗАДАНИЯ ПО ТЕМАМ =====================
INSERT INTO tasks (topic_id, title, description, order_num) VALUES
-- Первая программа
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb06', 'Задание 1 — Hello, World!', 'Открыть рабочую папку, создать main.go, объявить package main и func main. Вывести "Hello, World!". Сохранить и запустить.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb06', 'Задание 2 — Меняем текст', 'В программе из предыдущего задания поменяй вывод на любой другой текст. Сделай замены несколько раз, каждый раз сохраняя и запуская.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb06', 'Задание 3 — 3 раза с новой строки', 'Выбери любое слово и выведи его на экран 3 раза, каждый раз с новой строки.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb06', 'Задание 4 — 3 раза в одной строке', 'Выбери любое слово и выведи его на экран 3 раза в одной строке.', 4),

-- Устройство компьютера
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb07', 'Задание 1 — Элементы ПК', 'Проговорить назначение каждого элемента ПК. Зачем жёсткий диск и ОЗУ, как работают в связке. Почему нельзя обойтись только одним. Когда программа с диска попадает в ОЗУ и зачем.', 1),

-- Переменные
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb08', 'Задание 1 — Все типы', 'Создать переменные int, string, float64, bool коротким и длинным видом (с значением и без). Вывести все, перед каждой указывая название.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb08', 'Задание 2 — Операции', 'Создать переменные всех изученных типов. Выполнить +, -, *, /, %, +=, -=, *=, /=, %=, ++, --. Каждый раз выводить переменную до и после.', 2),

-- Условные ветвления
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'Задание 1 — Возраст', 'Задана age. Если age > 30 — "Тебе уже больше тридцатки!", иначе — "Ты ещё молодой!".', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'Задание 2 — Пиво', 'Если ≥ 18 — «Я продам тебе пиво.» Иначе если < 12 — «Ты чего малой совсем берега попутал пиво покупать?!» Иначе — «Алкоголь только от 18-ти лет».', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'Задание 3 — Литры', 'Задана liters. Если < 1 или > 3 — «Ты какой-то странный...» Иначе — «А ты знаешь золотую середину!»', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'Задание 4 — Два bool', 'beerDelicious и croutonsDelicious. Идём гулять только если оба true, иначе не идём. Вывести результат.', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'Задание 5 — Погода', 'weather (градусы). Подходит любая погода, кроме +3. Если подходит — «Сегодня я буду участвовать в гонке!»', 5),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb09', 'Задание 6 — Премиум', 'Bool: есть ли у друга премиум. Если нет — «Бро, купи себе премиум», иначе ничего.', 6),

-- Циклы
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb10', 'Задание 1 — 10 раз', 'Программа 10 раз выводит любую фразу. Важно: 10 раз писать fmt.Println руками — НЕверное решение (нужен цикл).', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb10', 'Задание 2 — Geometry Dash (простая)', 'Конечные уровни, без проигрыша. За каждое препятствие +5 очков. В конце вывести очки.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb10', 'Задание 3 — Geometry Dash (продвинутая)', 'Бесконечные уровни, возможность проигрыша. За препятствие +5. В конце — очки.', 3),

-- Функции
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb11', 'Задание 1 — Вывод слов', 'Две функции, которые выводят любые слова любое количество раз. Вызвать, миксуя с выводами в main.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb11', 'Задание 2 — Отель', 'Функция приветствия гостя по имени и сопровождения в выбранный номер.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb11', 'Задание 3 — Квадратное уравнение', 'Функция принимает a, b, c и находит корни. Вывести корни.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb11', 'Задание 4 — Математическая функция', 'Любая f(x): x², x³, ½x⁴… Go-функция с аргументами и возвратом. Вызвать из main.', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb11', 'Задание 5 — Глобальная переменная', 'Глобальная переменная + несколько функций, меняющих её. Вызвать и посмотреть промежуточные и итоговое значения.', 5),

-- defer
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb12', 'Задание 1 — defer в main', 'Отложенные анонимные функции с выводом в main + обычные выводы. Предугадать порядок, запустить, сравнить.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb12', 'Задание 2 — defer в функциях', 'Несколько функций с deferred и обычными выводами. Вызвать из main, предугадать порядок.', 2),

-- Указатели
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb13', 'Задание 1 — Адреса и значения', 'Указатели на int, string, bool, float64. Вывести адреса и значения через разыменование.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb13', 'Задание 2 — Функции с указателями', 'Для каждого типа — функция, принимающая указатель и меняющая значение. Вывести до и после.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb13', 'Задание 3 — nil-указатели', 'Указатели + парные nil. Функция: вывести указатель, если nil — сообщение, иначе значение.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb13', 'Задание 4 — Изменение через указатель', 'Дробная переменная в main. Функция меняет значение через указатель. Протестировать.', 4),

-- Структуры
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb14', 'Задание 1 — Своя структура', 'Придумать структуру, описать поля. Создать несколько экземпляров, вывести. Поменять поля, вывести до/после.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb14', 'Задание 2 — Валидация и методы', 'Ограничения на поля, методы с валидацией. Value vs pointer receiver. Конструктор с валидацией. Максимум выводов.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb14', 'Задание 3 — Квартира', 'Адрес (не пустой, не меняется), площадь > 10 (не меняется), этаж 1–100, стоимость > 0 (меняется). Структура + конструктор + методы.', 3),

-- Массивы / Слайсы / Мапы
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb16', 'Задание 1 — Массивы', 'Несколько массивов разных типов. Операции: элемент, вывод, изменение, циклы.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb16', 'Задание 2 — Слайсы', 'Слайсы: литерал, make без cap, make с cap. append, элемент, вывод, изменение, циклы.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb16', 'Задание 3 — Мапы', 'Несколько map (литерал и make). Добавление, удаление, изменение, получение с проверкой ok.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb16', 'Задание 4 — Конкурс собак', 'Структура: имя, оценка, вежливость. Если вежлива — +1 к оценке. Вывести до и после.', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb16', 'Задание 5 — Парковка', 'Места (A4, B8…) со стоимостью. Вывести места дешевле 500. Местам дороже 900 — скидка 10%. Выбрать подходящую структуру данных.', 5),

-- Пользовательский ввод
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb17', 'Задание 1 — Склад ингредиентов', 'Команды: добавить {ингредиент} {кол-во}; удалить {ингредиент} {кол-во} (проверка минуса и отсутствия); получить {ингредиент}; help; выйти.', 1),

-- Учебный проект Часть 1 (на заключении / после ввода)
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb18', 'Проект — ToDo list', 'Добавление задач (заголовок, текст, время, статус), список, done/del по заголовку, события ввода, help/add/list/del/done/events/exit. Хотя бы один пакет помимо main + сторонняя библиотека (например pp).', 1),

-- Интерфейсы
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb21', 'Задание 1 — Фигуры', 'Модуль геометрических фигур: площадь и периметр через интерфейс. Функция, принимающая разные фигуры.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb21', 'Задание 2 — Уведомления', 'Email, SMS, push. Один метод принимает массив уведомлений и «отправляет» (заглушки).', 2),

-- Обработка ошибок
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb22', 'Задание 1 — Калькулятор', 'Операции + − * /. Ошибки: деление на 0, аргументы вне [-1000; 1000]. В main — корректные и некорректные вызовы.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb22', 'Задание 2 — Банковский счёт', 'Выдача наличных, баланс, онлайн-оплата. Ошибка «Недостаточно средств» + 30% случайная ошибка. Бесконечный цикл симуляции.', 2),

-- Паника
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb23', 'Задание 1 — Вызвать паники', 'Поделить на ноль; записать в nil-map; обратиться к N+1 элементу слайса длины N; panic вручную. Стараться отловить recover.', 1),

-- Горутины и каналы
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb24', 'Задание 1 — Горутина N', 'Функция принимает N, 5 раз с интервалом 1с выводит «Я горутина N, делаю вывод в X раз». Запустить 3 горутины.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb24', 'Задание 2 — Канал со случайными', 'Функция пишет случайное число в канал. Несколько горутин, main читает все значения.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb24', 'Задание 3 — Анонимные горутины', '3 горутины через анонимные функции, каждая 3 раза выводит текст. Сравнить с ожиданиями.', 3),

-- select
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb25', 'Задание 1 — Три канала', 'chan int, string, float64. 3 горутины пишут в цикле (300ms, 1s, 5s). main читает через select.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb25', 'Задание 2 — select + default', '2 горутины спят 100–1000ms и пишут в канал. main спит 500ms, затем select + default.', 2),

-- Закрытие каналов
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb25', 'Задание 3 — Аксиомы каналов', 'Опробовать все аксиомы каналов руками (закрытие, чтение из закрытого, запись в закрытый и т.д.).', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb25', 'Задание 4 — Мнения интервьюера', 'Случайное N мнений. С интервалом 300–700ms пишет строку 5 символов в канал. main читает все и завершается.', 4),

-- Контекст
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb26', 'Задание 1 — Цепочка контекстов', 'parent ← Background, middle ← parent, child ← middle. 3 группы горутин. Разные порядки отмены — наблюдать поведение.', 1),

-- WaitGroup
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb27', 'Задание 1 — Огородники', 'Случайное число огородников, каждый «удобряет» 500–1000ms. Запустить в горутинах, дождаться через WaitGroup (без Sleep).', 1),

-- Mutex / Race
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb28', 'Задание 1 — Гонка счётчика', 'Счётчик голосов: создать гонку, зафиксировать. Решить атомиками и мьютексом, зафиксировать отсутствие гонки.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb28', 'Задание 2 — Письма фанатов', 'Фанаты пишут в слайс из разных горутин. Есть ли гонка? Как отловить? Устранить.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb28', 'Задание 3 — RWMutex', 'map[string]string с конкурентным доступом. Нагрузочные тесты Mutex vs RWMutex, сравнить время.', 3),

-- HTTP
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb29', 'Задание 1 — Случайная фраза', 'Хендлер со случайной фразой. Запустить и протестировать.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb29', 'Задание 2 — Три хендлера', 'Собака / кошка / корова на уникальных путях.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb29', 'Задание 3 — Сообщения', 'Принимать текстовые сообщения по HTTP, сохранять, выводить. Добавление и удаление по ID.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb29', 'Задание 4 — Статус-коды', 'Разные ответы и статус-коды в зависимости от цифры в запросе. Список + получение по ID (404).', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb29', 'Задание 5 — Методы', 'POST — создание, DELETE — удаление, GET — список. 405 при неверном методе.', 5),

-- JSON
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb30', 'Задание 1 — Пользователь JSON', 'POST: JSON пользователя → структура → вывод. GET: JSON заранее заготовленного пользователя.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb30', 'Задание 2 — Сообщения JSON', 'Сообщения как JSON (заголовок, индекс, текст, срочность). Список — JSON-массив. Фильтрация через query.', 2),

-- REST API
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb31', 'Задание 1 — Библиотека книг', 'CRUD + фильтрация по автору / прочитано. Поля: название, автор, страницы, прочитана, время добавления/прочтения.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb31', 'Проект — Угольная шахта', 'Игра-предприятие: шахтёры (горутины + интерфейс Miner), оборудование, HTTP REST, пассивный доход 1 уголь/сек, контекст, статистика.', 2),

-- Git
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb40', 'Задание 1 — Репозиторий', 'Папка + main.go, git init, GitHub, SSH, remote, add, commit, push. Проверить на GitHub.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb40', 'Задание 2 — Ветка и PR', 'Ветка feature/X, код, commit, push, PR, self code-review, правки, merge, pull main.', 2),

-- PostgreSQL
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'Задание 1 — Теория', 'Зачем БД, виды по месту хранения, реляционные БД, уникальный ID, типы PostgreSQL ↔ Go, NULL / NOT NULL.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'Задание 2 — Установка', 'Установить PostgreSQL + pgAdmin, подключиться.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'Задание 3 — pgx Ping', 'Ветка feature/postgres, pgx, Ping, неверные параметры, commit + PR.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'Задание 4 — Таблица books', 'Пакет для pgx. Таблица books: id, название, автор, рецензия, год, прочитана, даты.', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'Задание 5 — CRUD', 'Insert, Select all, Update by ID, Delete by IDs.', 5),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb41', 'Задание 6 — Пагинация', '20–50 книг. LIMIT 5 + OFFSET. Функция ListPages(N).', 6),

-- Миграции
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb43', 'Задание 1 — products v1', 'golang-migrate. Таблица products (название, цена). up/down.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb43', 'Задание 2 — Срок годности', 'Миграция v2: добавить срок годности. Откат.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb43', 'Задание 3 — Качественный товар', 'Столбец nullable bool. Миграция v3, тест up/down.', 3),

-- env + Makefile
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb44', 'Задание 1 — env в терминале', 'Создать my_age в терминале. Проверить в том же и в другом. Объяснить.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb44', 'Задание 2 — Чтение env', 'Программа читает my_age. Запуск с переменной и без.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb44', 'Задание 3 — Makefile hello', 'Таргет hello → echo «Привет, Makefile!»', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb44', 'Задание 4 — OUTPUT_COUNT', 'Программа по OUTPUT_COUNT. Makefile задаёт переменную и запускает.', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb44', 'Задание 5 — .env + users', 'CONN_STRING, таблица users, NEW_USER=YES/NO. .env + .gitignore. Makefile подхватывает .env.', 5),

-- Docker
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb45', 'Задание 1 — Установка', 'docker + compose. docker version, docker run hello-world.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb45', 'Задание 2 — Dockerfile', '«Hello from Docker!» ×5 с sleep. Dockerfile, build, run.', 2),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb45', 'Задание 3 — HTTP в Docker', 'POST/GET/DELETE /employees. Dockerfile, проброс порта, Makefile run-http-app.', 3),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb45', 'Задание 4 — Postgres в Docker', 'Postgres с volume + порт. make postgres-up. Проверка persistence.', 4),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb45', 'Задание 5 — docker-compose', 'app + postgres в одной сети. Проброс портов. Makefile-таргеты.', 5),

-- Системные сигналы
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb46', 'Задание 1 — SIGINT', 'Перехват SIGINT, вывод сообщения, программа не завершается сразу.', 1),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb46', 'Задание 2 — SIGTERM + workers', 'WORKERS_COUNT горутин на context. SIGTERM → cancel → Wait → exit.', 2),

-- Логирование
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb47', 'Задание 1 — zap-логгер', 'zap (консоль + файл). POST/GET /strings. Логировать время, метод, эндпоинт, размер, длительность, статус.', 1),

-- Архитектура
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb48', 'Задание 1 — ToDo + Postgres', 'ToDo list + PostgreSQL в Docker. Архитектура core/features, 3 слоя, логи, Makefile, миграции, SIGTERM, запуск локально и в Docker.', 1);
