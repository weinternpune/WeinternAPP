import { Router } from "express";
import { z } from "zod";
import { User, Course, Enrollment, Internship, Application, Payment, LiveSession } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
import { notify } from "../utils/events";
export const adminExtra = Router();
adminExtra.use(authenticate, requireRole("ADMIN"));

async function approvedMentor(id: string) {
  return User.findOne({ _id: id, role: "MENTOR", mentorStatus: "APPROVED", status: "ACTIVE" });
}

adminExtra.get("/courses-full", wrap(async (_req, res) => {
  const courses: any[] = await Course.find().select("-modules").populate("mentor", "name email").sort({ createdAt: -1 });
  const counts = await Enrollment.aggregate([{ $group: { _id: "$course", n: { $sum: 1 } } }]);
  const by = new Map<string, number>(counts.map((c: any) => [String(c._id), c.n as number]));
  res.json(courses.map((c) => ({ ...c.toJSON(), students: by.get(String(c._id)) ?? 0 })));
}));

adminExtra.post("/courses", wrap(async (req, res) => {
  const b = z.object({ title: z.string().min(3), description: z.string().min(3), category: z.string().min(2), level: z.string().default("Beginner"), priceInr: z.number().int().min(0).default(0), mentor: z.string().optional() }).parse(req.body);
  if (b.mentor && !(await approvedMentor(b.mentor))) return res.status(400).json({ error: "Pick an approved mentor" });
  const c = await Course.create({ ...b, status: "DRAFT" });
  await audit(req.user!.id, "COURSE_CREATED", c.id);
  if (b.mentor) await notify([b.mentor], "batch", "New batch assigned", `You are the lead mentor for ${c.title}.`, { course: c.id });
  res.status(201).json(c);
}));

// edit a course; set "mentor" to assign (or null to unassign)
adminExtra.patch("/courses/:id", wrap(async (req, res) => {
  const b = z.object({ title: z.string().min(3).optional(), description: z.string().optional(), category: z.string().optional(), priceInr: z.number().int().min(0).optional(), mentor: z.string().nullable().optional() }).parse(req.body);
  const c = await Course.findById(req.params.id);
  if (!c) return res.status(404).json({ error: "Course not found" });
  if (b.mentor && !(await approvedMentor(b.mentor))) return res.status(400).json({ error: "Pick an approved mentor" });
  const changedMentor = b.mentor !== undefined && String(c.mentor ?? "") !== String(b.mentor ?? "");
  if (b.title) c.title = b.title;
  if (b.description) c.description = b.description;
  if (b.category) c.category = b.category;
  if (b.priceInr !== undefined) c.priceInr = b.priceInr;
  if (b.mentor !== undefined) c.mentor = (b.mentor ?? undefined) as any;
  await c.save();
  await audit(req.user!.id, "COURSE_EDITED", c.id, b);
  if (changedMentor && b.mentor) await notify([b.mentor], "batch", "New batch assigned", `You are the lead mentor for ${c.title}.`, { course: c.id });
  res.json(c);
}));

adminExtra.get("/mentors/:id", wrap(async (req, res) => {
  const u = await User.findOne({ _id: req.params.id, role: "MENTOR" }).select("name email phone mentorStatus profile createdAt");
  if (!u) return res.status(404).json({ error: "Mentor not found" });
  res.json(u);
}));

// put a student into a course by hand (scholarship, offline payment, fixing a failed payment)
adminExtra.post("/enrollments", wrap(async (req, res) => {
  const b = z.object({ email: z.string().email(), course: z.string() }).parse(req.body);
  const st = await User.findOne({ email: b.email.toLowerCase(), role: "STUDENT" });
  const c = await Course.findById(b.course);
  if (!st || !c) return res.status(404).json({ error: "Student or course not found" });
  await Enrollment.findOneAndUpdate({ user: st.id, course: c.id }, { $setOnInsert: { user: st.id, course: c.id } }, { upsert: true });
  await audit(req.user!.id, "MANUAL_ENROLLMENT", st.id, { course: c.id });
  await notify([st.id], "enroll", "Enrolled", `You were enrolled in ${c.title}.`, { course: c.id });
  if (c.mentor) await notify([c.mentor], "enroll", "New mentee", `${st.name} joined ${c.title}.`, { course: c.id });
  res.status(201).json({ ok: true });
}));

adminExtra.get("/internships", wrap(async (_req, res) => {
  const list: any[] = await Internship.find().sort({ createdAt: -1 });
  const counts = await Application.aggregate([{ $group: { _id: "$internship", n: { $sum: 1 } } }]);
  const by = new Map<string, number>(counts.map((c: any) => [String(c._id), c.n as number]));
  res.json(list.map((i) => ({ ...i.toJSON(), applications: by.get(String(i._id)) ?? 0 })));
}));

adminExtra.post("/internships", wrap(async (req, res) => {
  const b = z.object({ title: z.string().min(3), org: z.string().min(2), workMode: z.enum(["Remote", "On-site", "Hybrid"]), durationWeeks: z.number().int().min(1).max(52), deadline: z.coerce.date(), published: z.boolean().default(false) }).parse(req.body);
  const i = await Internship.create(b);
  await audit(req.user!.id, "INTERNSHIP_CREATED", i.id);
  res.status(201).json(i);
}));

adminExtra.patch("/internships/:id", wrap(async (req, res) => {
  const b = z.object({ published: z.boolean() }).parse(req.body);
  const i = await Internship.findByIdAndUpdate(req.params.id, b, { new: true });
  if (!i) return res.status(404).json({ error: "Not found" });
  await audit(req.user!.id, b.published ? "INTERNSHIP_PUBLISHED" : "INTERNSHIP_UNPUBLISHED", i.id);
  res.json(i);
}));

adminExtra.get("/applications", wrap(async (_req, res) => {
  res.json(await Application.find().populate("user", "name email").populate("internship", "title org").sort({ createdAt: -1 }).limit(200));
}));

adminExtra.get("/payments", wrap(async (_req, res) => {
  res.json(await Payment.find().populate("user", "name email").populate("course", "title").sort({ createdAt: -1 }).limit(200));
}));

adminExtra.get("/sessions", wrap(async (_req, res) => {
  res.json(await LiveSession.find().populate("course", "title").sort({ startsAt: -1 }).limit(200));
}));
