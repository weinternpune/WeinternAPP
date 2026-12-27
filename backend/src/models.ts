import "./db";
import { Schema, model } from "mongoose";

export const ROLES = ["STUDENT", "MENTOR", "ADMIN", "FINANCE", "SUPPORT"] as const;
export type Role = (typeof ROLES)[number];

const ref = (to: string) => ({ type: Schema.Types.ObjectId, ref: to, required: true });
const T = { timestamps: { createdAt: true, updatedAt: false } };

export const User = model("User", new Schema({
  email: { type: String, required: true, unique: true, lowercase: true, trim: true },
  phone: { type: String, unique: true, sparse: true },
  passwordHash: { type: String, required: true },
  name: { type: String, required: true },
  role: { type: String, enum: ROLES, default: "STUDENT" },
  status: { type: String, enum: ["ACTIVE", "SUSPENDED", "DEACTIVATED"], default: "ACTIVE" },
  language: { type: String, default: "en" },
  mentorStatus: { type: String, enum: ["INCOMPLETE", "UNDER_REVIEW", "APPROVED", "SUSPENDED", "REJECTED"] },
  college: String,
  skills: [String],
  phoneVerified: { type: Boolean, default: false },
  onboarded: { type: Boolean, default: false },
  profile: Schema.Types.Mixed,
}, T));

const lesson = new Schema({ title: String, position: Number, videoKey: String, resourceUrl: String }); // videoKey = S3 key, never sent to clients
const modul = new Schema({ title: String, position: Number, lessons: [lesson] });

export const Course = model("Course", new Schema({
  title: { type: String, required: true },
  description: { type: String, required: true },
  category: { type: String, required: true },
  level: { type: String, default: "Beginner" },
  priceInr: { type: Number, default: 0 },
  status: { type: String, enum: ["DRAFT", "REVIEW", "PUBLISHED", "PAUSED", "ARCHIVED"], default: "DRAFT" },
  mentor: { type: Schema.Types.ObjectId, ref: "User" },
  modules: [modul],
}, T));

const enrollment = new Schema({ user: ref("User"), course: ref("Course"), progressPct: { type: Number, default: 0 } }, T);
enrollment.index({ user: 1, course: 1 }, { unique: true });
export const Enrollment = model("Enrollment", enrollment);

export const Payment = model("Payment", new Schema({
  user: ref("User"), course: ref("Course"), amountInr: Number,
  status: { type: String, enum: ["CREATED", "PAID", "FAILED", "REFUNDED"], default: "CREATED" },
  gatewayOrderId: { type: String, unique: true, sparse: true },
  gatewayPaymentId: { type: String, unique: true, sparse: true },
}, T));

export const LiveSession = model("LiveSession", new Schema({
  course: ref("Course"), topic: { type: String, required: true },
  startsAt: { type: Date, required: true }, endsAt: { type: Date, required: true },
  meetingUrl: String, status: { type: String, default: "SCHEDULED" },
}, T));

const attendance = new Schema({
  session: ref("LiveSession"), student: ref("User"),
  status: { type: String, enum: ["PRESENT", "ABSENT", "LATE", "EXCUSED"] }, markedBy: ref("User"),
}, T);
attendance.index({ session: 1, student: 1 }, { unique: true });
export const Attendance = model("Attendance", attendance);

export const Assignment = model("Assignment", new Schema({
  course: ref("Course"), title: String, instructions: String,
  maxMarks: { type: Number, default: 100 }, dueAt: Date,
}, T));

export const Submission = model("Submission", new Schema({
  assignment: ref("Assignment"), student: ref("User"), linkUrl: String, text: String,
  status: { type: String, enum: ["SUBMITTED", "UNDER_REVIEW", "REVISION_REQUIRED", "APPROVED", "REJECTED"], default: "SUBMITTED" },
  marks: Number, feedback: String,
}, T));

export const Internship = model("Internship", new Schema({
  title: String, org: String, workMode: String, durationWeeks: Number, deadline: Date,
  published: { type: Boolean, default: false },
}, T));

const application = new Schema({
  internship: ref("Internship"), user: ref("User"), coverLetter: String,
  status: { type: String, enum: ["APPLIED", "UNDER_REVIEW", "SHORTLISTED", "INTERVIEW", "SELECTED", "OFFER_RELEASED", "OFFER_ACCEPTED", "JOINED", "REJECTED", "WITHDRAWN"], default: "APPLIED" },
}, T);
application.index({ internship: 1, user: 1 }, { unique: true });
export const Application = model("Application", application);

export const AuditLog = model("AuditLog", new Schema({
  actor: ref("User"), action: String, target: String, detail: Schema.Types.Mixed,
}, T));

export const Otp = model("Otp", new Schema({
  key: { type: String, required: true },
  purpose: { type: String, required: true },
  codeHash: { type: String, required: true },
  expiresAt: { type: Date, expires: 0 },
  attempts: { type: Number, default: 0 },
}, T));

export const Notification = model("Notification", new Schema({
  user: ref("User"),
  kind: { type: String, default: "info" },
  title: String,
  body: String,
  data: Schema.Types.Mixed,
  read: { type: Boolean, default: false },
}, T));
