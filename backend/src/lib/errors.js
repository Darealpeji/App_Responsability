export class ApiError extends Error {
  constructor(status, message, details) {
    super(message);
    this.status = status;
    this.details = details;
  }
}

export function notFoundHandler(req, res) {
  res.status(404).json({ error: "not_found", message: "Route introuvable" });
}

export function errorHandler(err, req, res, next) {
  if (res.headersSent) return next(err);
  if (err instanceof ApiError) {
    return res.status(err.status).json({ error: err.message, details: err.details });
  }
  if (err && err.name === "ZodError") {
    return res.status(400).json({
      error: "validation_failed",
      message: "Données invalides",
      details: err.issues.map((i) => ({ path: i.path.join("."), message: i.message })),
    });
  }
  if (err && err.type === "entity.too.large") {
    return res.status(413).json({ error: "payload_too_large", message: "Requête trop volumineuse" });
  }
  req.log?.error?.(err);
  return res.status(500).json({ error: "internal_error", message: "Erreur interne du serveur" });
}
