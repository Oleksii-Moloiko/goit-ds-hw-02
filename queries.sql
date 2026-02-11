-- 1) всі задачі першого користувача
SELECT *
FROM tasks
WHERE user_id = (SELECT id FROM users ORDER BY id LIMIT 1);

-- 2) задачі зі статусом 'new'
SELECT *
FROM tasks
WHERE status_id = (SELECT id FROM status WHERE name='new');

-- 3) оновити статус першої задачі на 'in progress'
UPDATE tasks
SET status_id = (SELECT id FROM status WHERE name='in progress')
WHERE id = (SELECT id FROM tasks ORDER BY id LIMIT 1);

-- перевірка
SELECT t.id, t.title, s.name AS status
FROM tasks t
JOIN status s ON s.id = t.status_id
WHERE t.id = (SELECT id FROM tasks ORDER BY id LIMIT 1);

-- 4) користувачі без задач
SELECT *
FROM users
WHERE id NOT IN (SELECT DISTINCT user_id FROM tasks);

-- 5) додати нову задачу першому користувачу
INSERT INTO tasks(title, description, status_id, user_id)
SELECT
  'New task',
  'Created via SQL',
  (SELECT id FROM status WHERE name='new'),
  (SELECT id FROM users ORDER BY id LIMIT 1);

-- 6) задачі не completed
SELECT *
FROM tasks
WHERE status_id != (SELECT id FROM status WHERE name='completed');

-- 7) видалити останню задачу
DELETE FROM tasks
WHERE id = (SELECT id FROM tasks ORDER BY id DESC LIMIT 1);

-- 8) знайти користувачів по email (LIKE)
SELECT *
FROM users
WHERE email LIKE '%mail%';

-- 9) оновити ім'я першого користувача
UPDATE users
SET fullname = 'Updated Name'
WHERE id = (SELECT id FROM users ORDER BY id LIMIT 1);

-- 10) кількість задач по статусах
SELECT s.name, COUNT(t.id) AS tasks_count
FROM status s
LEFT JOIN tasks t ON t.status_id = s.id
GROUP BY s.id, s.name
ORDER BY s.name;

-- 11) домени (підказка, що підставляти в LIKE)
SELECT substr(email, instr(email,'@')+1) AS domain, COUNT(*) AS cnt
FROM users
GROUP BY domain
ORDER BY cnt DESC
LIMIT 5;

-- 11.2) задачі користувачів з доменом (заміни gmail.com на домен з попереднього запиту)
SELECT t.*
FROM tasks t
JOIN users u ON u.id = t.user_id
WHERE u.email LIKE '%@gmail.com';

-- 12) задачі без опису
SELECT *
FROM tasks
WHERE description IS NULL OR TRIM(description) = '';

-- 13) users + tasks зі статусом 'in progress'
SELECT u.fullname, u.email, t.id AS task_id, t.title
FROM tasks t
JOIN users u ON u.id = t.user_id
WHERE t.status_id = (SELECT id FROM status WHERE name='in progress')
ORDER BY u.fullname;

-- 14) users + кількість задач
SELECT u.id, u.fullname, u.email, COUNT(t.id) AS tasks_count
FROM users u
LEFT JOIN tasks t ON t.user_id = u.id
GROUP BY u.id, u.fullname, u.email
ORDER BY tasks_count DESC;

-- каскадний тест (виконувати в DBeaver вручну з підстановкою X):
-- 1) SELECT id FROM users ORDER BY id LIMIT 1;  -> X
-- 2) SELECT COUNT(*) AS before_cnt FROM tasks WHERE user_id = X;
-- 3) PRAGMA foreign_keys = ON; DELETE FROM users WHERE id = X;
-- 4) SELECT COUNT(*) AS after_cnt FROM tasks WHERE user_id = X;

