import { Router } from "express";
import { z } from "zod";
import { Course, Enrollment } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { hasAccess } from "../utils/entitlement";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
export const courses = Router();

const esc = (s: string) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

courses.get("/", wrap(async (req, res) => {
  const { q, category } = req.query as Record<string, string>;
  res.json(await Course.find({ status: "PUBLISHED", ...(category && { category }), ...(q && { title: new RegExp(esc(q), "i") }) })
    .select("title description category level priceInr").limit(50));
}));

courses.get("/mine", authenticate, wrap(async (req, res) => {
  res.json(await Enrollment.find({ user: req.user!.id }).populate("course", "title category level"));
}));

courses.get("/:id", authenticate, wrap(async (req, res) => {
  const c = await Course.findById(req.params.id);
  if (!c) return res.status(404).json({ error: "Course not found" });
  const modules = c.modules.map(m => ({ title: m.title, position: m.position, lessons: m.lessons.map(l => ({ id: l.id, title: l.title, position: l.position })) })); // no videoKey
  res.json({ id: c.id, title: c.title, description: c.description, priceInr: c.priceInr, modules, enrolled: await hasAccess(req.user!.id, c.id) });
}));

// Free enrollment only. Paid courses go through /payments.
courses.post("/:id/enroll", authenticate, wrap(async (req, res) => {
  const c = await Course.findById(req.params.id);
  if (!c || c.status !== "PUBLISHED") return res.status(404).json({ error: "Course not available" });
  if (c.priceInr > 0) return res.status(402).json({ error: "Payment required" });
  const e = await Enrollment.findOneAndUpdate({ user: req.user!.id, course: c.id }, { $setOnInsert: { user: req.user!.id, course: c.id } }, { upsert: true, new: true });
  res.status(201).json(e);
}));

courses.post("/", authenticate, requireRole("ADMIN", "MENTOR"), wrap(async (req, res) => {
  const b = z.object({ title: z.string(), description: z.string(), category: z.string(), level: z.string().optional(), priceInr: z.number().int().min(0).default(0) }).parse(req.body);
  const c = await Course.create({ ...b, mentor: req.user!.role === "MENTOR" ? req.user!.id : undefined });
  await audit(req.user!.id, "COURSE_CREATED", c.id);
  res.status(201).json(c);
}));
