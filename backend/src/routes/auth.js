import { Router } from "express";
import bcrypt from "bcryptjs";
import rateLimit from "express-rate-limit";
import { z } from "zod";
import { db } from "../lib/db.js";
import { ApiError } from "../lib/errors.js";
import { config } from "../config.js";
import { issueTokens, rotateRefreshToken, revokeRefreshToken } from "../lib/tokens.js";
import { requireAuth } from "../middleware/auth.js";

const router = Router();

const limiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 20,
  standardHeaders: "draft-7",
  legacyHeaders: false,
  message: { error: "rate_limited", message: "Trop de tentatives, réessaie dans une minute" },
});

const registerSchema = z.object({
  name: z.string().trim().min(1).max(60),
  email: z.string().trim().email().max(120),
  password: z.string().min(8).max(100),
  inviteCode: z.string().trim().length(8).optional(),
});

const loginSchema = z.object({
  email: z.string().trim().email(),
  password: z.string().min(1).max(100),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(1),
});

function publicUser(user) {
  return { id: user.id, name: user.name, email: user.email, familyId: user.family_id };
}

router.post("/register", limiter, (req, res, next) => {
  try {
    const body = registerSchema.parse(req.body);
    const email = body.email.toLowerCase();
    if (db.prepare("SELECT id FROM users WHERE email = ?").get(email)) {
      throw new ApiError(409, "email_taken", "Cet email est déjà utilisé");
    }
    let family;
    if (body.inviteCode) {
      family = db.prepare("SELECT * FROM families WHERE invite_code = ?").get(body.inviteCode.toUpperCase());
      if (!family) throw new ApiError(404, "invite_not_found", "Code d'invitation invalide");
    } else {
      const info = db
        .prepare("INSERT INTO families (name, invite_code) VALUES (?, ?)")
        .run(`Famille de ${body.name}`, config.newInviteCode());
      family = db.prepare("SELECT * FROM families WHERE id = ?").get(info.lastInsertRowid);
      db.prepare("INSERT INTO quests (family_id, name, goal_weeks) VALUES (?, '🎮 La Switch', 4)").run(family.id);
    }
    const hash = bcrypt.hashSync(body.password, 12);
    const info = db
      .prepare("INSERT INTO users (family_id, name, email, password_hash) VALUES (?, ?, ?, ?)")
      .run(family.id, body.name, email, hash);
    const user = db.prepare("SELECT * FROM users WHERE id = ?").get(info.lastInsertRowid);
    const tokens = issueTokens(user);
    res.status(201).json({ user: publicUser(user), family: { id: family.id, kidName: family.kid_name }, ...tokens });
  } catch (err) {
    next(err);
  }
});

router.post("/login", limiter, (req, res, next) => {
  try {
    const body = loginSchema.parse(req.body);
    const user = db.prepare("SELECT * FROM users WHERE email = ?").get(body.email.toLowerCase());
    if (!user || !bcrypt.compareSync(body.password, user.password_hash)) {
      throw new ApiError(401, "bad_credentials", "Email ou mot de passe incorrect");
    }
    const tokens = issueTokens(user);
    res.json({ user: publicUser(user), ...tokens });
  } catch (err) {
    next(err);
  }
});

router.post("/refresh", (req, res, next) => {
  try {
    const body = refreshSchema.parse(req.body);
    const tokens = rotateRefreshToken(body.refreshToken);
    if (!tokens) throw new ApiError(401, "invalid_refresh", "Jeton de rafraîchissement invalide");
    res.json(tokens);
  } catch (err) {
    next(err);
  }
});

router.get("/me", requireAuth, (req, res) => {
  res.json({ user: publicUser(req.user) });
});

router.post("/logout", (req, res, next) => {
  try {
    const body = refreshSchema.parse(req.body);
    revokeRefreshToken(body.refreshToken);
    res.status(204).end();
  } catch (err) {
    next(err);
  }
});

export default router;
