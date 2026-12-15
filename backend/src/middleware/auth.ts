import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";
import { Role } from "../models";

export interface AuthUser { id: string; role: Role }
declare global { namespace Express { interface Request { user?: AuthUser } } }

export const sign = (u: AuthUser) => jwt.sign(u, process.env.JWT_SECRET!, { expiresIn: "7d" });

export function authenticate(req: Request, res: Response, next: NextFunction) {
  const h = req.headers.authorization;
  if (!h?.startsWith("Bearer ")) return res.status(401).json({ error: "Not signed in" });
  try { req.user = jwt.verify(h.slice(7), process.env.JWT_SECRET!) as AuthUser; next(); }
  catch { res.status(401).json({ error: "Session expired" }); }
}

// Enforced on the server; hiding buttons in the UI is never enough.
export const requireRole = (...roles: Role[]) => (req: Request, res: Response, next: NextFunction) =>
  req.user && roles.includes(req.user.role) ? next() : res.status(403).json({ error: "Permission denied" });
