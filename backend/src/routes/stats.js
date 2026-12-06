import { Router } from "express";
import { db, getOrCreateWeek, weekWithTasks } from "../lib/db.js";
import { requireAuth } from "../middleware/auth.js";
import { weekKey } from "../lib/week.js";

const router = Router();
router.use(requireAuth);

router.get("/", (req, res, next) => {
  try {
    const family = db.prepare("SELECT kid_name, switch_goal_weeks FROM families WHERE id = ?").get(req.user.family_id);
    const totalEuros = db
      .prepare("SELECT COALESCE(SUM(amount), 0) AS total FROM rewards WHERE family_id = ?")
      .get(req.user.family_id).total;
    const perfectWeeks = db
      .prepare("SELECT COUNT(*) AS c FROM rewards WHERE family_id = ?")
      .get(req.user.family_id).c;
    const quests = db
      .prepare("SELECT id, name, goal_weeks FROM quests WHERE family_id = ? ORDER BY created_at, id")
      .all(req.user.family_id)
      .map((q) => ({
        id: q.id,
        name: q.name,
        goalWeeks: q.goal_weeks,
        perfectWeeks,
        unlocked: perfectWeeks >= q.goal_weeks,
      }));
    const currentKey = weekKey();
    const week = getOrCreateWeek(req.user.family_id, currentKey);
    const full = weekWithTasks(week);
    const doneCount = full.tasks.filter((t) => t.done).length;
    res.json({
      kidName: family.kid_name,
      totalEuros,
      perfectWeeks,
      switchGoalWeeks: family.switch_goal_weeks,
      switchUnlocked: perfectWeeks >= family.switch_goal_weeks,
      quests,
      currentWeek: {
        weekStart: currentKey,
        doneCount,
        total: 7,
        perfect: doneCount === 7,
      },
    });
  } catch (err) {
    next(err);
  }
});

export default router;
