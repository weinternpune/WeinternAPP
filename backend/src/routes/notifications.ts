import { Router } from "express";
import { Notification } from "../models";
import { authenticate } from "../middleware/auth";
import { wrap } from "../utils/wrap";
export const notifications = Router();
notifications.use(authenticate);

notifications.get("/", wrap(async (req, res) => res.json(await Notification.find({ user: req.user!.id }).sort({ createdAt: -1 }).limit(100))));
notifications.get("/unread-count", wrap(async (req, res) => res.json({ count: await Notification.countDocuments({ user: req.user!.id, read: false }) })));
notifications.patch("/read-all", wrap(async (req, res) => { await Notification.updateMany({ user: req.user!.id, read: false }, { read: true }); res.json({ ok: true }); }));
notifications.patch("/:id/read", wrap(async (req, res) => { await Notification.updateOne({ _id: req.params.id, user: req.user!.id }, { read: true }); res.json({ ok: true }); }));
