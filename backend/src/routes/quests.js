import { Router } from "express";
import { z } from "zod";
import { db } from "../lib/db.js";
import { ApiError } from "../lib/errors.js";
import { requireAuth } from "../middleware/auth.js";
import { weekKey } from "../lib/week.js";

const router = Router();
router.use(requireAuth);

const questSchema = z.object({
  name: z.string().trim().min(1).max(60),
  goalWeeks: z.number().int().min(1).max(52),
});

function serializeQuest(q) {
  const perfectWeeks = db
    .prepare("SELECT COUNT(*) AS c FROM rewards WHERE family_id = ? AND week_start >= ?")
    .get(q.family_id, q.start_week || "0000-00-00").c;
  return {
    id: q.id,
    name: q.name,
    goalWeeks: q.goal_weeks,
    startWeek: q.start_week,
    perfectWeeks,
    unlocked: perfectWeeks >= q.goal_weeks,
  };
}

router.get("/", (req, res, next) => {
  try {
    const rows = db
      .prepare("SELECT * FROM quests WHERE family_id = ? ORDER BY created_at, id")
      .all(req.user.family_id);
    res.json({ quests: rows.map(serializeQuest) });
  } catch (err) {
    next(err);
  }
});

router.post("/", (req, res, next) => {
  try {
    const body = questSchema.parse(req.body);
    const info = db
      .prepare("INSERT INTO quests (family_id, name, goal_weeks, start_week) VALUES (?, ?, ?, ?)")
      .run(req.user.family_id, body.name, body.goalWeeks, weekKey(new Date()));
    const q = db.prepare("SELECT * FROM quests WHERE id = ?").get(Number(info.lastInsertRowid));
    res.status(201).json(serializeQuest(q));
  } catch (err) {
    next(err);
  }
});

router.delete("/:id", (req, res, next) => {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new ApiError(400, "invalid_id", "id invalide");
    const info = db.prepare("DELETE FROM quests WHERE id = ? AND family_id = ?").run(id, req.user.family_id);
    if (info.changes === 0) throw new ApiError(404, "quest_not_found", "Quête introuvable");
    res.status(204).end();
  } catch (err) {
    next(err);
  }
});

export default router;
