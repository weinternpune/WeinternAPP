import { Router } from "express";
import { z } from "zod";
import { isValidObjectId } from "mongoose";
import { Course, Enrollment, LiveSession, Attendance, Assignment, Submission } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { hasAccess } from "../utils/entitlement";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
export const teaching = Router();
teaching.use(authenticate);
const oid = z.string().refine(isValidObjectId, "Invalid id");

// ---- Live sessions
teaching.get("/sessions", wrap(async (req, res) => {
  let filter = {};
  if (req.user!.role === "STUDENT") filter = { course: { $in: await Enrollment.find({ user: req.user!.id }).distinct("course") } };
  else if (req.user!.role === "MENTOR") filter = { course: { $in: await Course.find({ mentor: req.user!.id }).distinct("_id") } };
  res.json(await LiveSession.find(filter).sort({ startsAt: 1 }).populate("course", "title").limit(100));
}));

teaching.post("/sessions", requireRole("MENTOR", "ADMIN"), wrap(async (req, res) => {
  const b = z.object({ course: oid, topic: z.string(), startsAt: z.coerce.date(), endsAt: z.coerce.date(), meetingUrl: z.string().url().optional() }).parse(req.body);
  const c = await Course.findById(b.course);
  if (!c || (req.user!.role === "MENTOR" && c.mentor?.toString() !== req.user!.id)) return res.status(403).json({ error: "Not your course" });
  const s = await LiveSession.create(b);
  await audit(req.user!.id, "SESSION_CREATED", s.id);
  res.status(201).json(s);
  // TODO(prd) overlap check, notifications, live-class provider SDK
}));

teaching.post("/sessions/:id/attendance", requireRole("MENTOR", "ADMIN"), wrap(async (req, res) => {
  const rows = z.array(z.object({ student: oid, status: z.enum(["PRESENT", "ABSENT", "LATE", "EXCUSED"]) })).parse(req.body);
  for (const r of rows) {
    const old = await Attendance.findOneAndUpdate({ session: req.params.id, student: r.student }, { status: r.status, markedBy: req.user!.id }, { upsert: true, new: false });
    if (old && old.status !== r.status) await audit(req.user!.id, "ATTENDANCE_EDITED", req.params.id, { student: r.student, from: old.status, to: r.status });
  }
  res.json({ saved: rows.length });
}));

// ---- Assignments
teaching.get("/courses/:id/assignments", wrap(async (req, res) => {
  if (req.user!.role === "STUDENT" && !(await hasAccess(req.user!.id, req.params.id))) return res.status(403).json({ error: "Enroll first" });
  res.json(await Assignment.find({ course: req.params.id }));
}));

teaching.post("/assignments/:id/submit", requireRole("STUDENT"), wrap(async (req, res) => {
  const b = z.object({ linkUrl: z.string().url().optional(), text: z.string().optional() }).refine(v => v.linkUrl || v.text, "Add a link or text").parse(req.body);
  const a = await Assignment.findById(req.params.id);
  if (!a || !(await hasAccess(req.user!.id, a.course.toString()))) return res.status(403).json({ error: "Not allowed" });
  res.status(201).json(await Submission.create({ ...b, assignment: a.id, student: req.user!.id }));
}));

teaching.get("/submissions", requireRole("MENTOR", "ADMIN"), wrap(async (req, res) => {
  let filter: any = { status: { $in: ["SUBMITTED", "UNDER_REVIEW"] } };
  if (req.user!.role === "MENTOR") {
    const courseIds = await Course.find({ mentor: req.user!.id }).distinct("_id");
    filter.assignment = { $in: await Assignment.find({ course: { $in: courseIds } }).distinct("_id") };
  }
  res.json(await Submission.find(filter).populate("student", "name").populate("assignment", "title").limit(100));
}));

teaching.post("/submissions/:id/grade", requireRole("MENTOR", "ADMIN"), wrap(async (req, res) => {
  const b = z.object({ marks: z.number().int().min(0), feedback: z.string(), status: z.enum(["APPROVED", "REJECTED", "REVISION_REQUIRED"]) }).parse(req.body);
  const s = await Submission.findByIdAndUpdate(req.params.id, b, { new: true });
  if (!s) return res.status(404).json({ error: "Submission not found" });
  await audit(req.user!.id, "SUBMISSION_GRADED", s.id, b);
  res.json(s);
}));

// ---- Mentor home dashboard
async function mentorBatches(mentorId: string) {
  const courses = await Course.find({ mentor: mentorId }).select("title category");
  const counts = await Enrollment.aggregate([
    { $match: { course: { $in: courses.map((c) => c._id) } } },
    { $group: { _id: "$course", n: { $sum: 1 } } },
  ]);
  const byCourse = new Map<string, number>(counts.map((c: any) => [String(c._id), c.n as number]));
  return courses.map((c) => ({ id: c.id, title: c.title, category: c.category, students: byCourse.get(String(c._id)) ?? 0 }));
}

teaching.get("/mentor/batches", requireRole("MENTOR"), wrap(async (req, res) => {
  res.json(await mentorBatches(req.user!.id));
}));

teaching.get("/mentor/dashboard", requireRole("MENTOR"), wrap(async (req, res) => {
  const batches = await mentorBatches(req.user!.id);
  const courseIds = batches.map((b) => b.id);
  const start = new Date(); start.setHours(0, 0, 0, 0);
  const end = new Date(start); end.setDate(end.getDate() + 1);
  const [students, classesToday, assignmentIds, next] = await Promise.all([
    Enrollment.distinct("user", { course: { $in: courseIds } }),
    LiveSession.countDocuments({ course: { $in: courseIds }, startsAt: { $gte: start, $lt: end } }),
    Assignment.find({ course: { $in: courseIds } }).distinct("_id"),
    LiveSession.findOne({ course: { $in: courseIds }, endsAt: { $gte: new Date() } }).sort({ startsAt: 1 }).populate("course", "title"),
  ]);
  const pendingTasks = await Submission.countDocuments({ assignment: { $in: assignmentIds }, status: { $in: ["SUBMITTED", "UNDER_REVIEW"] } });
  const nextCourse: any = next?.course;
  res.json({
    activeBatches: batches.length,
    totalStudents: students.length,
    classesToday,
    pendingTasks,
    upcoming: next && {
      id: next.id, topic: next.topic, courseTitle: nextCourse?.title ?? "",
      startsAt: next.startsAt, endsAt: next.endsAt, meetingUrl: next.meetingUrl,
      students: batches.find((b) => b.id === String(nextCourse?._id))?.students ?? 0,
    },
    batches,
  });
}));

teaching.get("/mentor/batches/:id/students", requireRole("MENTOR", "ADMIN"), wrap(async (req, res) => {
  const c = await Course.findById(req.params.id);
  if (!c || (req.user!.role === "MENTOR" && c.mentor?.toString() !== req.user!.id)) return res.status(403).json({ error: "Not your batch" });
  const rows = await Enrollment.find({ course: c.id }).populate("user", "name email").limit(500);
  res.json(rows.map((e: any) => ({ id: e.user?.id, name: e.user?.name, email: e.user?.email, progressPct: e.progressPct })));
}));

teaching.post("/assignments", requireRole("MENTOR", "ADMIN"), wrap(async (req, res) => {
  const b = z.object({ course: oid, title: z.string().min(3), instructions: z.string().default(""), maxMarks: z.number().int().min(1).max(1000).default(100), dueAt: z.coerce.date() }).parse(req.body);
  const c = await Course.findById(b.course);
  if (!c || (req.user!.role === "MENTOR" && c.mentor?.toString() !== req.user!.id)) return res.status(403).json({ error: "Not your batch" });
  const a = await Assignment.create(b);
  await audit(req.user!.id, "ASSIGNMENT_CREATED", a.id);
  res.status(201).json(a);
}));
