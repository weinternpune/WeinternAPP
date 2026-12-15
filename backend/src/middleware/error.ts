import { Request, Response, NextFunction } from "express";
import { ZodError } from "zod";
export function errorHandler(err: any, _req: Request, res: Response, _next: NextFunction) {
  if (err instanceof ZodError) return res.status(400).json({ error: "Invalid input", issues: err.issues });
  if (err?.name === "CastError") return res.status(400).json({ error: "Invalid id" });
  console.error(err);
  res.status(500).json({ error: "Something went wrong" });
}
