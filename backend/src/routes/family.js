import { Router } from "express";
import { z } from "zod";
import { db } from "../lib/db.js";
import { ApiError } from "../lib/errors.js";
import { requireAuth } from "../middleware/auth.js";
import { TASKS } from "../lib/week.js";

const router = Router();
router.use(requireAuth);

const DEFAULT_TASK_NAMES = TASKS.map((t) => t.task);

function taskNamesOf(family) {
  if (!family.task_names) return DEFAULT_TASK_NAMES;
  try {
    const arr = JSON.parse(family.task_names);
    if (Array.isArray(arr) && arr.length === 7 && arr.every((x) => typeof x === "string")) return arr;
  } catch (_) {}
  return DEFAULT_TASK_NAMES;
}

const settingsSchema = z.object({
  kidName: z.string().trim().min(1).max(40).optional(),
  taskNames: z.array(z.string().trim().min(1).max(60)).length(7).optional(),
});

function familyPayload(family) {
  return {
    id: family.id,
    name: family.name,
    kidName: family.kid_name,
    inviteCode: family.invite_code,
    taskNames: taskNamesOf(family),
  };
}

router.get("/", (req, res, next) => {
  try {
    const family = db.prepare("SELECT * FROM families WHERE id = ?").get(req.user.family_id);
    if (!family) throw new ApiError(404, "family_not_found", "Famille introuvable");
    const members = db
      .prepare("SELECT id, name, email, created_at FROM users WHERE family_id = ? ORDER BY created_at")
      .all(family.id);
    res.json({ ...familyPayload(family), members });
  } catch (err) {
    next(err);
  }
});

router.put("/", (req, res, next) => {
  try {
    const body = settingsSchema.parse(req.body);
    const family = db.prepare("SELECT * FROM families WHERE id = ?").get(req.user.family_id);
    if (!family) throw new ApiError(404, "family_not_found", "Famille introuvable");
    const kidName = body.kidName ?? family.kid_name;
    const taskNames = body.taskNames ?? taskNamesOf(family);
    db.prepare("UPDATE families SET kid_name = ?, task_names = ? WHERE id = ?").run(
      kidName,
      JSON.stringify(taskNames),
      family.id
    );
    const updated = db.prepare("SELECT * FROM families WHERE id = ?").get(family.id);
    res.json(familyPayload(updated));
  } catch (err) {
    next(err);
  }
});

export default router;
