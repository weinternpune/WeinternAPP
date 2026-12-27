import { Request, Response, NextFunction } from "express";
import { Course, Enrollment, LiveSession, Assignment, Submission, Application, User, Notification, Payment } from "../models";

export async function notify(userIds: any[], kind: string, title: string, body: string, data: object = {}) {
  const ids = [...new Set(userIds.filter(Boolean).map((x) => String(x)))];
  if (!ids.length) return;
  await Notification.insertMany(ids.map((user) => ({ user, kind, title, body, data })));
}

const admins = async () => (await User.find({ role: "ADMIN", status: "ACTIVE" }).select("_id")).map((u: any) => u._id);
const studentsOf = (course: any) => Enrollment.find({ course }).distinct("user");
const when = (d: Date) => d.toLocaleString("en-IN", { day: "numeric", month: "short", hour: "numeric", minute: "2-digit", timeZone: "Asia/Kolkata" });

// Runs after a successful write request and creates the notifications for the other apps.
export function eventHooks(req: Request, res: Response, next: NextFunction) {
  const url = req.originalUrl.split("?")[0];
  res.on("finish", () => {
    if (req.method === "GET" || res.statusCode >= 300) return;
    after(req.method, url, req).catch((e) => console.error("notify failed:", e.message));
  });
  next();
}

async function after(method: string, url: string, req: Request) {
  const b: any = req.body ?? {};
  const me = req.user?.id;
  let m: RegExpMatchArray | null;

  if (method === "POST" && url === "/teaching/sessions") {
    const s: any = await LiveSession.findOne({ course: b.course }).sort({ createdAt: -1 }).populate("course", "title");
    if (s) await notify(await studentsOf(s.course._id), "class", "New class scheduled", `${s.topic} • ${s.course.title} • ${when(s.startsAt)}`, { session: s.id });
  } else if (method === "POST" && url === "/teaching/assignments") {
    const a: any = await Assignment.findOne({ course: b.course }).sort({ createdAt: -1 }).populate("course", "title");
    if (a) await notify(await studentsOf(a.course._id), "task", "New assignment", `${a.title} • ${a.course.title} • due ${when(a.dueAt)}`, { assignment: a.id });
  } else if (method === "POST" && (m = url.match(/^\/teaching\/assignments\/([^/]+)\/submit$/))) {
    const a: any = await Assignment.findById(m[1]).populate("course", "mentor title");
    const st: any = await User.findById(me).select("name");
    if (a?.course?.mentor) await notify([a.course.mentor], "submission", "New submission", `${st?.name ?? "A student"} submitted "${a.title}"`, { assignment: a.id });
  } else if (method === "POST" && (m = url.match(/^\/teaching\/submissions\/([^/]+)\/grade$/))) {
    const s: any = await Submission.findById(m[1]).populate("assignment", "title maxMarks");
    if (s) await notify([s.student], "grade", s.status === "REVISION_REQUIRED" ? "Revision requested" : "Assignment graded", `${s.assignment?.title}: ${s.status === "REVISION_REQUIRED" ? "your mentor asked for changes" : `${s.marks}/${s.assignment?.maxMarks ?? 100}`}`, { submission: s.id });
  } else if (method === "PATCH" && (m = url.match(/^\/admin\/mentors\/([^/]+)\/verify$/))) {
    const ok = b.decision === "APPROVED";
    await notify([m[1]], "verification", ok ? "You are approved!" : "Verification update", ok ? "Your mentor profile is verified. Your dashboard is now unlocked." : "Your application was not approved. Please contact support.", {});
  } else if (method === "PATCH" && url === "/mentor/onboarding") {
    const u: any = await User.findById(me).select("name");
    await notify(await admins(), "mentor", "New mentor application", `${u?.name ?? "A mentor"} submitted profile and documents for verification.`, { mentor: me });
  } else if (method === "POST" && (m = url.match(/^\/courses\/([^/]+)\/enroll$/))) {
    const c: any = await Course.findById(m[1]).select("title mentor");
    const st: any = await User.findById(me).select("name");
    if (c) {
      await notify([me], "enroll", "Enrolled", `You are enrolled in ${c.title}.`, { course: c.id });
      if (c.mentor) await notify([c.mentor], "enroll", "New mentee", `${st?.name ?? "A student"} joined ${c.title}.`, { course: c.id });
    }
  } else if (method === "POST" && url === "/payments/verify") {
    const p: any = await Payment.findOne({ gatewayOrderId: b.orderId }).populate("course", "title mentor");
    if (p?.status === "PAID") {
      await notify([p.user], "enroll", "Payment received", `You are enrolled in ${p.course?.title}.`, {});
      if (p.course?.mentor) await notify([p.course.mentor], "enroll", "New mentee", `A student joined ${p.course.title}.`, {});
    }
  } else if (method === "POST" && (m = url.match(/^\/internships\/([^/]+)\/apply$/))) {
    const a: any = await Application.findOne({ internship: m[1], user: me }).populate("internship", "title");
    const st: any = await User.findById(me).select("name");
    if (a) await notify(await admins(), "internship", "New internship application", `${st?.name ?? "A student"} applied for ${a.internship?.title}.`, { application: a.id });
  } else if (method === "PATCH" && (m = url.match(/^\/internships\/applications\/([^/]+)$/))) {
    const a: any = await Application.findById(m[1]).populate("internship", "title");
    if (a) await notify([a.user], "internship", "Application update", `${a.internship?.title}: ${String(a.status).replace(/_/g, " ").toLowerCase()}`, { application: a.id });
  }
}
