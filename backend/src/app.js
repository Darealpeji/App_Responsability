import express from "express";
import helmet from "helmet";
import cors from "cors";
import { config } from "./config.js";
import { logger } from "./lib/logger.js";
import { notFoundHandler, errorHandler } from "./lib/errors.js";
import authRoutes from "./routes/auth.js";
import familyRoutes from "./routes/family.js";
import weeksRoutes from "./routes/weeks.js";
import statsRoutes from "./routes/stats.js";
import questsRoutes from "./routes/quests.js";

export function createApp() {
  const app = express();
  app.disable("x-powered-by");
  app.use(helmet());
  app.use(cors({ origin: config.corsOrigin === "*" ? true : config.corsOrigin.split(",") }));
  app.use(express.json({ limit: "100kb" }));
  app.use((req, res, next) => {
    req.log = logger.child({ reqId: req.id });
    next();
  });

  app.get("/health", (req, res) => res.json({ status: "ok", time: new Date().toISOString() }));

  app.use("/api/auth", authRoutes);
  app.use("/api/family", familyRoutes);
  app.use("/api/weeks", weeksRoutes);
  app.use("/api/stats", statsRoutes);
  app.use("/api/quests", questsRoutes);

  app.use(notFoundHandler);
  app.use(errorHandler);
  return app;
}
