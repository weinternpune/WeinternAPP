import { Router } from "express";
import { z } from "zod";
import { User, Course, Payment, AuditLog, ROLES } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
export const admin = Router();
admin.use(authenticate, requireRole("ADMIN"));

const esc = (s: string) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
const FIELDS = "name email role status mentorStatus createdAt";

admin.get("/stats", wrap(async (_req, res) => {
  const [students, mentors, pendingMentors, courses, paid] = await Promise.all([
    User.countDocuments({ role: "STUDENT" }),
    User.countDocuments({ role: "MENTOR" }),
    User.countDocuments({ role: "MENTOR", mentorStatus: "UNDER_REVIEW" }),
    Course.countDocuments({ status: "PUBLISHED" }),
    Payment.aggregate([{ $match: { status: "PAID" } }, { $group: { _id: null, total: { $sum: "$amountInr" } } }]),
  ]);
  res.json({ students, mentors, pendingMentors, courses, revenueInr: paid[0]?.total ?? 0 });
}));

admin.get("/users", wrap(async (req, res) => {
  const { role, q } = z.object({ role: z.enum(ROLES).optional(), q: z.string().optional() }).parse(req.query);
  const rx = q ? new RegExp(esc(q), "i") : null;
  res.json(await User.find({ ...(role && { role }), ...(rx && { $or: [{ name: rx }, { email: rx }] }) }).select(FIELDS).sort({ createdAt: -1 }).limit(100));
}));

admin.patch("/users/:id/status", wrap(async (req, res) => {
  const { status, reason } = z.object({ status: z.enum(["ACTIVE", "SUSPENDED", "DEACTIVATED"]), reason: z.string().min(3) }).parse(req.body);
  const u = await User.findByIdAndUpdate(req.params.id, { status }, { new: true }).select(FIELDS);
  if (!u) return res.status(404).json({ error: "User not found" });
  await audit(req.user!.id, "USER_STATUS", u.id, { status, reason });
  res.json(u);
}));

admin.patch("/mentors/:id/verify", wrap(async (req, res) => {
  const { decision } = z.object({ decision: z.enum(["APPROVED", "REJECTED"]) }).parse(req.body);
  const u = await User.findOneAndUpdate({ _id: req.params.id, role: "MENTOR" }, { mentorStatus: decision }, { new: true }).select(FIELDS);
  if (!u) return res.status(404).json({ error: "Mentor not found" });
  await audit(req.user!.id, "MENTOR_" + decision, u.id);
  res.json(u);
}));

admin.get("/courses", wrap(async (_req, res) => res.json(await Course.find().select("-modules").sort({ createdAt: -1 }))));
admin.patch("/courses/:id/status", wrap(async (req, res) => {
  const { status } = z.object({ status: z.enum(["DRAFT", "REVIEW", "PUBLISHED", "PAUSED", "ARCHIVED"]) }).parse(req.body);
  const c = await Course.findByIdAndUpdate(req.params.id, { status }, { new: true }).select("-modules");
  if (!c) return res.status(404).json({ error: "Course not found" });
  await audit(req.user!.id, "COURSE_" + status, c.id);
  res.json(c);
}));

admin.get("/audit", wrap(async (_req, res) => res.json(await AuditLog.find().sort({ createdAt: -1 }).limit(100))));
