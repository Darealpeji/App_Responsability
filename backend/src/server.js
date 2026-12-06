import { createApp } from "./app.js";
import { config } from "./config.js";
import { logger } from "./lib/logger.js";

const app = createApp();
app.listen(config.port, config.host, () => {
  logger.info(`API missions-champion démarrée sur http://${config.host}:${config.port}`);
});
