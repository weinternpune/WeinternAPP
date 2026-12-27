import { Router } from "express";
import { Submission, Attendance } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { wrap } from "../utils/wrap";
export const student = Router();
student.use(authenticate, requireRole("STUDENT"));

student.get("/submissions", wrap(async (req, res) => {
  res.json(await Submission.find({ student: req.user!.id }).populate("assignment", "title maxMarks dueAt").sort({ createdAt: -1 }).limit(200));
}));

student.get("/attendance", wrap(async (req, res) => {
  const rows: any[] = await Attendance.find({ student: req.user!.id }).populate({ path: "session", select: "topic startsAt course", populate: { path: "course", select: "title" } }).sort({ createdAt: -1 }).limit(200);
  const total = rows.length;
  const present = rows.filter((r) => r.status === "PRESENT").length;
  const late = rows.filter((r) => r.status === "LATE").length;
  const absent = rows.filter((r) => r.status === "ABSENT").length;
  res.json({ summary: { total, present, late, absent, pct: total ? Math.round(((present + late) / total) * 100) : 0 }, rows });
}));
