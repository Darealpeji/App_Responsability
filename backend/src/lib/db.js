import { DatabaseSync } from "node:sqlite";
import fs from "node:fs";
import path from "node:path";
import { config } from "../config.js";
import { weekKey } from "./week.js";

fs.mkdirSync(path.dirname(config.dbPath), { recursive: true });

export const db = new DatabaseSync(config.dbPath);
db.exec("PRAGMA journal_mode = WAL");
db.exec("PRAGMA foreign_keys = ON");

db.exec(`
CREATE TABLE IF NOT EXISTS families (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  kid_name TEXT NOT NULL DEFAULT 'mon fils',
  switch_goal_weeks INTEGER NOT NULL DEFAULT 4 CHECK (switch_goal_weeks BETWEEN 1 AND 52),
  invite_code TEXT NOT NULL UNIQUE,
  task_names TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  family_id INTEGER NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  password_hash TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TEXT NOT NULL,
  revoked INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS weeks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  family_id INTEGER NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  week_start TEXT NOT NULL,
  perfect_awarded INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE (family_id, week_start)
);

CREATE TABLE IF NOT EXISTS tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  week_id INTEGER NOT NULL REFERENCES weeks(id) ON DELETE CASCADE,
  day_index INTEGER NOT NULL CHECK (day_index BETWEEN 0 AND 6),
  done INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE (week_id, day_index)
);

CREATE TABLE IF NOT EXISTS rewards (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  family_id INTEGER NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  week_start TEXT NOT NULL,
  amount INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE (family_id, week_start)
);

CREATE INDEX IF NOT EXISTS idx_users_family ON users(family_id);
CREATE INDEX IF NOT EXISTS idx_weeks_family ON weeks(family_id, week_start);
CREATE INDEX IF NOT EXISTS idx_tasks_week ON tasks(week_id);
CREATE TABLE IF NOT EXISTS quests (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  family_id INTEGER NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  goal_weeks INTEGER NOT NULL CHECK (goal_weeks BETWEEN 1 AND 52),
  start_week TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_rewards_family ON rewards(family_id);
CREATE INDEX IF NOT EXISTS idx_quests_family ON quests(family_id);
`);

try {
  db.exec("ALTER TABLE families ADD COLUMN task_names TEXT");
} catch (_) {}
try {
  db.exec("ALTER TABLE quests ADD COLUMN start_week TEXT");
} catch (_) {}
const legacyQuests = db.prepare("SELECT id, created_at FROM quests WHERE start_week IS NULL").all();
for (const q of legacyQuests) {
  const d = new Date(q.created_at.replace(" ", "T") + "Z");
  db.prepare("UPDATE quests SET start_week = ? WHERE id = ?").run(weekKey(d), q.id);
}

export function getOrCreateWeek(familyId, weekStart) {
  let week = db.prepare("SELECT * FROM weeks WHERE family_id = ? AND week_start = ?").get(familyId, weekStart);
  if (!week) {
    const info = db.prepare("INSERT INTO weeks (family_id, week_start) VALUES (?, ?)").run(familyId, weekStart);
    week = db.prepare("SELECT * FROM weeks WHERE id = ?").get(Number(info.lastInsertRowid));
    const insertTask = db.prepare("INSERT INTO tasks (week_id, day_index, done) VALUES (?, ?, 0)");
    for (let i = 0; i < 7; i++) insertTask.run(week.id, i);
  }
  return week;
}

export function weekWithTasks(week) {
  const tasks = db.prepare("SELECT day_index, done, updated_at FROM tasks WHERE week_id = ? ORDER BY day_index").all(week.id);
  return { ...week, tasks };
}

export function awardPerfectWeek(familyId, weekStart) {
  const existing = db.prepare("SELECT id FROM rewards WHERE family_id = ? AND week_start = ?").get(familyId, weekStart);
  if (existing) return false;
  db.prepare("INSERT INTO rewards (family_id, week_start, amount) VALUES (?, ?, 1)").run(familyId, weekStart);
  db.prepare("UPDATE weeks SET perfect_awarded = 1 WHERE family_id = ? AND week_start = ?").run(familyId, weekStart);
  return true;
}
