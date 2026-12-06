import { Router } from "express";
import { z } from "zod";
import { db } from "../lib/db.js";
import { ApiError } from "../lib/errors.js";
import { requireAuth } from "../middleware/auth.js";

const router = Router();
router.use(requireAuth);

const settingsSchema = z.object({
  kidName: z.string().trim().min(1).max(40).optional(),
  switchGoalWeeks: z.number().int().min(1).max(52).optional(),
});

router.get("/", (req, res, next) => {
  try {
    const family = db.prepare("SELECT id, name, kid_name, switch_goal_weeks, invite_code FROM families WHERE id = ?").get(req.user.family_id);
    if (!family) throw new ApiError(404, "family_not_found", "Famille introuvable");
    const members = db
      .prepare("SELECT id, name, email, created_at FROM users WHERE family_id = ? ORDER BY created_at")
      .all(family.id);
    res.json({
      id: family.id,
      name: family.name,
      kidName: family.kid_name,
      switchGoalWeeks: family.switch_goal_weeks,
      inviteCode: family.invite_code,
      members,
    });
  } catch (err) {
    next(err);
  }
});

router.put("/", (req, res, next) => {
  try {
    const body = settingsSchema.parse(req.body);
    const family = db.prepare("SELECT * FROM families WHERE id = ?").get(req.user.family_id);
    if (!family) throw new ApiError(404, "family_not_found", "Famille introuvable");
    db.prepare("UPDATE families SET kid_name = ?, switch_goal_weeks = ? WHERE id = ?").run(
      body.kidName ?? family.kid_name,
      body.switchGoalWeeks ?? family.switch_goal_weeks,
      family.id
    );
    const updated = db.prepare("SELECT id, name, kid_name, switch_goal_weeks, invite_code FROM families WHERE id = ?").get(family.id);
    res.json({ id: updated.id, name: updated.name, kidName: updated.kid_name, switchGoalWeeks: updated.switch_goal_weeks, inviteCode: updated.invite_code });
  } catch (err) {
    next(err);
  }
});

export default router;
