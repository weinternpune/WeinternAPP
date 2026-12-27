import { Router } from "express";
import { z } from "zod";
import { User } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
export const mentor = Router();
mentor.use(authenticate, requireRole("MENTOR"));

// Profile setup + documents are submitted together; an admin then approves or rejects.
mentor.patch("/onboarding", wrap(async (req, res) => {
  const b = z.object({ profile: z.record(z.any()) }).parse(req.body);
  const me = await User.findById(req.user!.id);
  if (!me) return res.status(404).json({ error: "Not found" });
  if (me.mentorStatus === "APPROVED") return res.status(409).json({ error: "Already approved" });
  me.mentorStatus = "UNDER_REVIEW";
  me.profile = { ...(me.profile as object | undefined), ...b.profile, submittedAt: new Date().toISOString() };
  await me.save();
  await audit(me.id, "MENTOR_SUBMITTED", me.id);
  res.json({ mentorStatus: me.mentorStatus });
}));

mentor.patch("/profile", wrap(async (req, res) => {
  const b = z.object({ name: z.string().min(2).optional(), profile: z.record(z.any()).optional() }).parse(req.body);
  const me = await User.findById(req.user!.id);
  if (!me) return res.status(404).json({ error: "Not found" });
  if (b.name) me.name = b.name;
  if (b.profile) me.profile = { ...(me.profile as object | undefined), ...b.profile };
  await me.save();
  res.json({ ok: true });
}));

mentor.get("/profile", wrap(async (req, res) => {
  const me = await User.findById(req.user!.id).select("name email phone mentorStatus profile language createdAt");
  res.json(me);
}));
