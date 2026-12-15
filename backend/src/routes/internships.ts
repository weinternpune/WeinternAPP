import { Router } from "express";
import { z } from "zod";
import { Internship, Application } from "../models";
import { authenticate, requireRole } from "../middleware/auth";
import { wrap } from "../utils/wrap";
import { audit } from "../utils/audit";
export const internships = Router();

internships.get("/", wrap(async (_req, res) => res.json(await Internship.find({ published: true, deadline: { $gte: new Date() } }))));

internships.post("/:id/apply", authenticate, requireRole("STUDENT"), wrap(async (req, res) => {
  const b = z.object({ coverLetter: z.string().optional() }).parse(req.body);
  if (!(await Internship.exists({ _id: req.params.id, published: true }))) return res.status(404).json({ error: "Internship not found" });
  try { res.status(201).json(await Application.create({ internship: req.params.id, user: req.user!.id, coverLetter: b.coverLetter })); }
  catch (e: any) { if (e.code === 11000) return res.status(409).json({ error: "You already applied" }); throw e; }
}));

internships.get("/applications/mine", authenticate, wrap(async (req, res) =>
  res.json(await Application.find({ user: req.user!.id }).populate("internship"))));

internships.patch("/applications/:id", authenticate, requireRole("ADMIN"), wrap(async (req, res) => {
  const { status } = z.object({ status: z.enum(["UNDER_REVIEW", "SHORTLISTED", "INTERVIEW", "SELECTED", "OFFER_RELEASED", "REJECTED"]) }).parse(req.body);
  const a = await Application.findByIdAndUpdate(req.params.id, { status }, { new: true });
  if (!a) return res.status(404).json({ error: "Application not found" });
  await audit(req.user!.id, "APPLICATION_STATUS", a.id, { status });
  res.json(a);
}));
