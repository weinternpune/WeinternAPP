import { Router } from "express";
import crypto from "crypto";
import { z } from "zod";
import { Course, Payment, Enrollment } from "../models";
import { authenticate } from "../middleware/auth";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
export const payments = Router();

const ensureEnrollment = (user: any, course: any) =>
  Enrollment.findOneAndUpdate({ user, course }, { $setOnInsert: { user, course } }, { upsert: true, new: true });

// 1) Create order. TODO(prd): call Razorpay Orders API here and store the real order id.
payments.post("/order", authenticate, wrap(async (req, res) => {
  const { courseId } = z.object({ courseId: z.string() }).parse(req.body);
  const c = await Course.findById(courseId);
  if (!c || c.status !== "PUBLISHED" || c.priceInr === 0) return res.status(400).json({ error: "Course is not purchasable" });
  const p = await Payment.create({ user: req.user!.id, course: c.id, amountInr: c.priceInr, gatewayOrderId: `order_${crypto.randomUUID()}` });
  res.status(201).json({ paymentId: p.id, orderId: p.gatewayOrderId, amountInr: p.amountInr, keyId: process.env.RAZORPAY_KEY_ID });
}));

// 2) Verify signature on the server. Never trust the client saying "paid".
payments.post("/verify", authenticate, wrap(async (req, res) => {
  const b = z.object({ orderId: z.string(), paymentId: z.string(), signature: z.string() }).parse(req.body);
  const p = await Payment.findOne({ gatewayOrderId: b.orderId });
  if (!p || p.user.toString() !== req.user!.id) return res.status(404).json({ error: "Order not found" });
  if (p.status === "PAID") { await ensureEnrollment(p.user, p.course); return res.json({ status: "PAID" }); } // idempotent
  const expected = crypto.createHmac("sha256", process.env.RAZORPAY_KEY_SECRET || "").update(`${b.orderId}|${b.paymentId}`).digest("hex");
  const ok = expected.length === b.signature.length && crypto.timingSafeEqual(Buffer.from(expected), Buffer.from(b.signature));
  if (!ok) { p.status = "FAILED"; await p.save(); return res.status(400).json({ error: "Payment verification failed" }); }
  p.status = "PAID"; p.gatewayPaymentId = b.paymentId; await p.save();
  await ensureEnrollment(p.user, p.course);
  await audit(req.user!.id, "PAYMENT_VERIFIED", p.id);
  res.json({ status: "PAID" });
  // TODO(prd) webhook endpoint with signature check for missed callbacks, invoices, refunds
}));
