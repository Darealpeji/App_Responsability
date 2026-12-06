import crypto from "node:crypto";

const isProd = process.env.NODE_ENV === "production";

function secret(name, fallback) {
  if (process.env[name]) return process.env[name];
  if (isProd) throw new Error(`Missing required env var ${name} in production`);
  return fallback;
}

export const config = {
  port: Number(process.env.PORT || 3000),
  host: process.env.HOST || "0.0.0.0",
  dbPath: process.env.DB_PATH || new URL("../data/missions.db", import.meta.url).pathname,
  jwtAccessSecret: secret("JWT_ACCESS_SECRET", "dev-access-secret-change-me"),
  jwtRefreshSecret: secret("JWT_REFRESH_SECRET", "dev-refresh-secret-change-me"),
  accessTokenTtl: "15m",
  refreshTokenTtl: "30d",
  refreshTokenTtlMs: 30 * 24 * 3600 * 1000,
  corsOrigin: process.env.CORS_ORIGIN || "*",
  inviteCode: process.env.FAMILY_INVITE_CODE || null,
  newInviteCode: () => {
    const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    let code = "";
    for (let i = 0; i < 8; i++) code += alphabet[crypto.randomInt(alphabet.length)];
    return code;
  },
};
