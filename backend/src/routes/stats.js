import { Router } from "express";
import { db, getOrCreateWeek, weekWithTasks } from "../lib/db.js";
import { requireAuth } from "../middleware/auth.js";
import { weekKey } from "../lib/week.js";

const router = Router();
router.use(requireAuth);

router.get("/", (req, res, next) => {
  try {
    const family = db.prepare("SELECT kid_name FROM families WHERE id = ?").get(req.user.family_id);
    const totalEuros = db
      .prepare("SELECT COALESCE(SUM(amount), 0) AS total FROM rewards WHERE family_id = ?")
      .get(req.user.family_id).total;
    const perfectWeeks = db
      .prepare("SELECT COUNT(*) AS c FROM rewards WHERE family_id = ?")
      .get(req.user.family_id).c;
    const quests = db
      .prepare("SELECT id, family_id, name, goal_weeks, start_week FROM quests WHERE family_id = ? ORDER BY created_at, id")
      .all(req.user.family_id)
      .map((q) => {
        const since = db
          .prepare("SELECT COUNT(*) AS c FROM rewards WHERE family_id = ? AND week_start >= ?")
          .get(q.family_id, q.start_week || "0000-00-00").c;
        return {
          id: q.id,
          name: q.name,
          goalWeeks: q.goal_weeks,
          startWeek: q.start_week,
          perfectWeeks: since,
          unlocked: since >= q.goal_weeks,
        };
      });
    const currentKey = weekKey();
    const week = getOrCreateWeek(req.user.family_id, currentKey);
    const full = weekWithTasks(week);
    const doneCount = full.tasks.filter((t) => t.done).length;
    res.json({
      kidName: family.kid_name,
      totalEuros,
      perfectWeeks,
      currentWeek: {
        weekStart: currentKey,
        doneCount,
        total: 7,
        perfect: doneCount === 7,
      },
      quests,
    });
  } catch (err) {
    next(err);
  }
});

export default router;
