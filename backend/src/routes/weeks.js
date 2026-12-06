import { Router } from "express";
import { z } from "zod";
import { db, getOrCreateWeek, weekWithTasks, awardPerfectWeek } from "../lib/db.js";
import { ApiError } from "../lib/errors.js";
import { requireAuth } from "../middleware/auth.js";
import { TASKS, isValidWeekStart, weekKey, addDaysToWeek } from "../lib/week.js";

const router = Router();
router.use(requireAuth);

const taskSchema = z.object({ done: z.boolean() });

function serializeWeek(week, taskNames) {
  const full = weekWithTasks(week);
  const names = taskNames || TASKS.map((t) => t.task);
  const tasks = TASKS.map((t, i) => ({
    index: i,
    day: t.day,
    emoji: t.emoji,
    task: names[i] ?? t.task,
    done: full.tasks[i] ? !!full.tasks[i].done : false,
    updatedAt: full.tasks[i]?.updated_at ?? null,
  }));
  const doneCount = tasks.filter((t) => t.done).length;
  return {
    weekStart: full.week_start,
    perfectAwarded: !!full.perfect_awarded,
    doneCount,
    total: 7,
    tasks,
  };
}

function familyTaskNames(familyId) {
  const f = db.prepare("SELECT task_names FROM families WHERE id = ?").get(familyId);
  if (!f || !f.task_names) return null;
  try {
    return JSON.parse(f.task_names);
  } catch {
    return null;
  }
}

function mustWeek(req) {
  const key = req.params.weekStart;
  if (!isValidWeekStart(key)) {
    throw new ApiError(400, "invalid_week", "weekStart doit être un lundi au format YYYY-MM-DD");
  }
  return key;
}

router.get("/", (req, res, next) => {
  try {
    const from = typeof req.query.from === "string" && isValidWeekStart(req.query.from) ? req.query.from : addDaysToWeek(weekKey(), -28 * 7);
    const to = typeof req.query.to === "string" && isValidWeekStart(req.query.to) ? req.query.to : weekKey();
    const names = familyTaskNames(req.user.family_id);
    const rows = db
      .prepare("SELECT * FROM weeks WHERE family_id = ? AND week_start BETWEEN ? AND ? ORDER BY week_start DESC")
      .all(req.user.family_id, from, to);
    res.json({ weeks: rows.map((w) => serializeWeek(w, names)) });
  } catch (err) {
    next(err);
  }
});

router.get("/:weekStart", (req, res, next) => {
  try {
    const key = mustWeek(req);
    const week = getOrCreateWeek(req.user.family_id, key);
    res.json(serializeWeek(week, familyTaskNames(req.user.family_id)));
  } catch (err) {
    next(err);
  }
});

router.put("/:weekStart/tasks/:index", (req, res, next) => {
  try {
    const key = mustWeek(req);
    const index = Number(req.params.index);
    if (!Number.isInteger(index) || index < 0 || index > 6) {
      throw new ApiError(400, "invalid_index", "index doit être un entier entre 0 et 6");
    }
    const body = taskSchema.parse(req.body);
    const week = getOrCreateWeek(req.user.family_id, key);
    db.prepare("UPDATE tasks SET done = ?, updated_at = datetime('now') WHERE week_id = ? AND day_index = ?").run(
      body.done ? 1 : 0,
      week.id,
      index
    );
    const doneCount = db.prepare("SELECT COUNT(*) AS c FROM tasks WHERE week_id = ? AND done = 1").get(week.id).c;
    let awarded = false;
    if (doneCount === 7) {
      awarded = awardPerfectWeek(req.user.family_id, key);
    } else {
      db.prepare("DELETE FROM rewards WHERE family_id = ? AND week_start = ?").run(req.user.family_id, key);
      db.prepare("UPDATE weeks SET perfect_awarded = 0 WHERE id = ?").run(week.id);
    }
    const updated = db.prepare("SELECT * FROM weeks WHERE id = ?").get(week.id);
    res.json({ ...serializeWeek(updated, familyTaskNames(req.user.family_id)), justAwarded: awarded });
  } catch (err) {
    next(err);
  }
});

router.post("/:weekStart/reset", (req, res, next) => {
  try {
    const key = mustWeek(req);
    const week = getOrCreateWeek(req.user.family_id, key);
    db.prepare("UPDATE tasks SET done = 0, updated_at = datetime('now') WHERE week_id = ?").run(week.id);
    db.prepare("UPDATE weeks SET perfect_awarded = 0 WHERE id = ?").run(week.id);
    db.prepare("DELETE FROM rewards WHERE family_id = ? AND week_start = ?").run(req.user.family_id, key);
    const updated = db.prepare("SELECT * FROM weeks WHERE id = ?").get(week.id);
    res.json(serializeWeek(updated, familyTaskNames(req.user.family_id)));
  } catch (err) {
    next(err);
  }
});

export default router;
