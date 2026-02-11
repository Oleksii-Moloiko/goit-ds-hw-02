import random
import sqlite3
from faker import Faker

DB_PATH = "/Users/user/goIT/DSML/goit-ds-hw-02/tasks.db"
STATUSES = ["new", "in progress", "completed"]

fake = Faker()

def seed():
    conn = sqlite3.connect(DB_PATH)
    conn.execute("PRAGMA foreign_keys = ON;")
    cur = conn.cursor()

    # 1) status (додаємо, якщо їх ще нема)
    for s in STATUSES:
        cur.execute("INSERT OR IGNORE INTO status(name) VALUES (?)", (s,))

    # 2) users
    users_count = 15
    fake.unique.clear()
    for _ in range(users_count):
        fullname = fake.name()
        email = fake.unique.email()
        cur.execute(
            "INSERT INTO users(fullname, email) VALUES (?, ?)",
            (fullname, email),
        )

    # дістанемо id користувачів та статусів
    cur.execute("SELECT id FROM users")
    user_ids = [row[0] for row in cur.fetchall()]

    cur.execute("SELECT id FROM status")
    status_ids = [row[0] for row in cur.fetchall()]

    # 3) tasks
    tasks_count = 60
    for _ in range(tasks_count):
        title = fake.sentence(nb_words=5).rstrip(".")
        # 25% задач без опису (для одного з запитів)
        description = None if random.random() < 0.25 else fake.paragraph(nb_sentences=2)
        status_id = random.choice(status_ids)
        user_id = random.choice(user_ids)

        cur.execute(
            """
            INSERT INTO tasks(title, description, status_id, user_id)
            VALUES (?, ?, ?, ?)
            """,
            (title, description, status_id, user_id),
        )

    conn.commit()
    conn.close()
    print("✅ Seed completed: status/users/tasks inserted into tasks.db")

if __name__ == "__main__":
    seed()

