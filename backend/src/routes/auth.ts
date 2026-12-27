import { Router } from "express";
import bcrypt from "bcryptjs";
import crypto from "crypto";
import { z } from "zod";
import { User, Otp } from "../models";
import { sign, authenticate } from "../middleware/auth";
import { wrap } from "../utils/wrap";
export const auth = Router();

const isProd = process.env.NODE_ENV === "production";
const hashOtp = (code: string) => crypto.createHash("sha256").update(code + (process.env.JWT_SECRET || "")).digest("hex");

async function issueOtp(key: string, purpose: string) {
  const code = String(crypto.randomInt(100000, 1000000));
  await Otp.deleteMany({ key, purpose });
  await Otp.create({ key, purpose, codeHash: hashOtp(code), expiresAt: new Date(Date.now() + 5 * 60_000) });
  console.log(`[DEV OTP] ${purpose} for ${key}: ${code}`); // TODO(prd): send via an SMS/email provider (MSG91, Twilio...)
  return code;
}

async function checkOtp(key: string, purpose: string, code: string) {
  const o = await Otp.findOne({ key, purpose });
  if (!o) return false;
  if ((o.attempts ?? 0) >= 5) { await o.deleteOne(); return false; }
  if (o.codeHash !== hashOtp(code)) { o.attempts = (o.attempts ?? 0) + 1; await o.save(); return false; }
  await o.deleteOne();
  return true;
}

// Accepts an email or a mobile number (with or without +91).
async function findByIdentifier(raw: string) {
  const id = raw.trim().toLowerCase();
  if (id.includes("@")) return User.findOne({ email: id });
  const digits = id.replace(/[^\d]/g, "").slice(-10);
  return User.findOne({ phone: { $in: [digits, "+91" + digits] } });
}

auth.post("/register", wrap(async (req, res) => {
  const b = z.object({
    name: z.string().min(2),
    email: z.string().email(),
    password: z.string().min(8),
    phone: z.string().regex(/^\+91[6-9]\d{9}$/, "Enter a valid Indian mobile number"),
  }).parse(req.body);
  if (await User.exists({ $or: [{ email: b.email.toLowerCase() }, { phone: b.phone }] })) return res.status(409).json({ error: "Email or mobile number is already registered" });
  const u = await User.create({ name: b.name, email: b.email, phone: b.phone, passwordHash: await bcrypt.hash(b.password, 10) });
  res.status(201).json({ token: sign({ id: u.id, role: u.role as any }), user: { id: u.id, name: u.name, role: u.role } });
}));

// Each client app declares who it is. A student token can never be issued to the mentor app, and so on.
const APP_ROLES = { student: ["STUDENT"], mentor: ["MENTOR"], admin: ["ADMIN", "FINANCE", "SUPPORT"] } as const;

auth.post("/login", wrap(async (req, res) => {
  const b = z.object({ identifier: z.string().optional(), email: z.string().optional(), password: z.string(), app: z.enum(["student", "mentor", "admin"]) }).parse(req.body);
  const id = b.identifier ?? b.email;
  if (!id) return res.status(400).json({ error: "Enter your email or mobile number" });
  const u = await findByIdentifier(id);
  if (!u || !(await bcrypt.compare(b.password, u.passwordHash))) return res.status(401).json({ error: "Wrong email/mobile or password" });
  if (u.status !== "ACTIVE") return res.status(403).json({ error: "Account is not active" });
  if (!(APP_ROLES[b.app] as readonly string[]).includes(u.role as string)) return res.status(403).json({ error: `This account cannot use the ${b.app} app` });
  if (u.role === "MENTOR" && (u.mentorStatus === "REJECTED" || u.mentorStatus === "SUSPENDED")) return res.status(403).json({ error: "Your mentor account is not active" });
  res.json({ token: sign({ id: u.id, role: u.role as any }), user: { id: u.id, name: u.name, role: u.role, mentorStatus: u.mentorStatus, language: u.language, onboarded: u.onboarded, phoneVerified: u.phoneVerified } });
}));

auth.get("/me", authenticate, wrap(async (req, res) => {
  const u = await User.findById(req.user!.id).select("name email role status mentorStatus language onboarded phoneVerified");
  if (!u || u.status !== "ACTIVE") return res.status(401).json({ error: "Session expired" });
  res.json(u);
}));

// Onboarding answers (education, skills, goals...)
auth.patch("/profile", authenticate, wrap(async (req, res) => {
  const b = z.object({
    education: z.string().max(60).optional(),
    skills: z.array(z.string().max(40)).max(30).optional(),
    college: z.string().max(120).optional(),
    graduationYear: z.string().max(8).optional(),
    background: z.string().max(40).optional(),
    interests: z.array(z.string().max(40)).max(30).optional(),
    experience: z.string().max(40).optional(),
    careerGoal: z.string().max(60).optional(),
    language: z.enum(["en", "hi"]).optional(),
  }).parse(req.body);
  const { skills, college, language, ...rest } = b;
  const u = await User.findByIdAndUpdate(
    req.user!.id,
    { ...(skills && { skills }), ...(college && { college }), ...(language && { language }), profile: rest, onboarded: true },
    { new: true }
  ).select("name email role onboarded language");
  res.json(u);
}));

// ---- Mobile verification (signed-in user)
auth.post("/otp/send", authenticate, wrap(async (req, res) => {
  const code = await issueOtp(req.user!.id, "phone");
  res.json({ sent: true, ...(isProd ? {} : { devCode: code }) });
}));

auth.post("/otp/verify", authenticate, wrap(async (req, res) => {
  const { code } = z.object({ code: z.string().regex(/^\d{6}$/) }).parse(req.body);
  if (!(await checkOtp(req.user!.id, "phone", code))) return res.status(400).json({ error: "Invalid or expired code" });
  await User.findByIdAndUpdate(req.user!.id, { phoneVerified: true });
  res.json({ verified: true });
}));

// ---- Forgot / reset password. Same reply whether or not the account exists.
auth.post("/forgot", wrap(async (req, res) => {
  const { identifier } = z.object({ identifier: z.string().min(3) }).parse(req.body);
  const u = await findByIdentifier(identifier);
  const code = u && u.status === "ACTIVE" ? await issueOtp(u.id, "reset") : undefined;
  res.json({ sent: true, ...(!isProd && code ? { devCode: code } : {}) });
}));

auth.post("/reset", wrap(async (req, res) => {
  const b = z.object({ identifier: z.string().min(3), code: z.string().regex(/^\d{6}$/), password: z.string().min(8) }).parse(req.body);
  const u = await findByIdentifier(b.identifier);
  if (!u || !(await checkOtp(u.id, "reset", b.code))) return res.status(400).json({ error: "Invalid or expired code" });
  u.passwordHash = await bcrypt.hash(b.password, 10);
  await u.save();
  res.json({ ok: true });
}));

// ---- Login with mobile OTP (used by the mentor app)
const loginRoles = { student: "STUDENT", mentor: "MENTOR" } as const;

auth.post("/otp/login/send", wrap(async (req, res) => {
  const b = z.object({ phone: z.string().regex(/^\d{10}$/), app: z.enum(["student", "mentor"]) }).parse(req.body);
  const u = await findByIdentifier(b.phone);
  const ok = u && u.status === "ACTIVE" && u.role === loginRoles[b.app];
  const code = ok ? await issueOtp(u!.id, "login") : undefined;
  res.json({ sent: true, ...(!isProd && code ? { devCode: code } : {}) });
}));

auth.post("/otp/login/verify", wrap(async (req, res) => {
  const b = z.object({ phone: z.string().regex(/^\d{10}$/), code: z.string().regex(/^\d{6}$/), app: z.enum(["student", "mentor"]) }).parse(req.body);
  const u = await findByIdentifier(b.phone);
  if (!u || u.status !== "ACTIVE" || u.role !== loginRoles[b.app] || !(await checkOtp(u.id, "login", b.code))) return res.status(400).json({ error: "Invalid or expired code" });
  if (u.role === "MENTOR" && (u.mentorStatus === "REJECTED" || u.mentorStatus === "SUSPENDED")) return res.status(403).json({ error: "Your mentor account is not active" });
  res.json({ token: sign({ id: u.id, role: u.role as any }), user: { id: u.id, name: u.name, email: u.email, role: u.role, mentorStatus: u.mentorStatus, language: u.language, onboarded: u.onboarded } });
}));
