import { ApiError } from "../lib/errors.js";
import { verifyAccessToken } from "../lib/tokens.js";
import { db } from "../lib/db.js";

export function requireAuth(req, res, next) {
  const header = req.headers.authorization || "";
  const [scheme, token] = header.split(" ");
  if (scheme !== "Bearer" || !token) {
    return next(new ApiError(401, "missing_token", "Jeton d'authentification requis"));
  }
  try {
    const payload = verifyAccessToken(token);
    const user = db
      .prepare("SELECT id, family_id, name, email, created_at FROM users WHERE id = ?")
      .get(payload.sub);
    if (!user) return next(new ApiError(401, "unknown_user", "Utilisateur introuvable"));
    req.user = user;
    next();
  } catch {
    return next(new ApiError(401, "invalid_token", "Jeton invalide ou expiré"));
  }
}
