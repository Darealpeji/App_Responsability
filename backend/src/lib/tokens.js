import crypto from "node:crypto";
import jwt from "jsonwebtoken";
import { config } from "../config.js";
import { db } from "./db.js";

export function hashToken(token) {
  return crypto.createHash("sha256").update(token).digest("hex");
}

export function signAccessToken(user) {
  return jwt.sign({ sub: user.id, fam: user.family_id, typ: "access" }, config.jwtAccessSecret, {
    expiresIn: config.accessTokenTtl,
  });
}

export function signRefreshToken(user) {
  const token = jwt.sign({ sub: user.id, typ: "refresh", jti: crypto.randomUUID() }, config.jwtRefreshSecret, {
    expiresIn: config.refreshTokenTtl,
  });
  const expiresAt = new Date(Date.now() + config.refreshTokenTtlMs).toISOString();
  db.prepare("INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)").run(
    user.id,
    hashToken(token),
    expiresAt
  );
  return token;
}

export function issueTokens(user) {
  return { accessToken: signAccessToken(user), refreshToken: signRefreshToken(user) };
}

export function verifyAccessToken(token) {
  const payload = jwt.verify(token, config.jwtAccessSecret);
  if (payload.typ !== "access") throw new Error("wrong token type");
  return payload;
}

export function rotateRefreshToken(token) {
  let payload;
  try {
    payload = jwt.verify(token, config.jwtRefreshSecret);
  } catch {
    return null;
  }
  if (payload.typ !== "refresh") return null;
  const row = db
    .prepare("SELECT * FROM refresh_tokens WHERE token_hash = ? AND revoked = 0 AND expires_at > datetime('now')")
    .get(hashToken(token));
  if (!row || row.user_id !== payload.sub) return null;
  db.prepare("UPDATE refresh_tokens SET revoked = 1 WHERE id = ?").run(row.id);
  const user = db.prepare("SELECT * FROM users WHERE id = ?").get(payload.sub);
  if (!user) return null;
  return issueTokens(user);
}

export function revokeRefreshToken(token) {
  db.prepare("UPDATE refresh_tokens SET revoked = 1 WHERE token_hash = ?").run(hashToken(token));
}
