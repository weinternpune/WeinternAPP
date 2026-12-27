import "dotenv/config";
import express from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
import { connectDb } from "./db";
import { auth } from "./routes/auth";
import { courses } from "./routes/courses";
import { payments } from "./routes/payments";
import { teaching } from "./routes/teaching";
import { internships } from "./routes/internships";
import { admin } from "./routes/admin";
import { mentor } from "./routes/mentor";
import { errorHandler } from "./middleware/error";
import { eventHooks } from "./utils/events";
import { notifications } from "./routes/notifications";
import { student } from "./routes/student";
import { adminExtra } from "./routes/adminExtra";

const app = express();
app.use(helmet());
app.use(cors({ origin: (process.env.CORS_ORIGINS || "").split(",").filter(Boolean) }));
app.use(express.json({ limit: "1mb" }));
app.use(eventHooks);
app.use("/auth", rateLimit({ windowMs: 15 * 60_000, limit: 50 }), auth);
app.get("/health", (_q, r) => r.json({ ok: true }));
app.use("/courses", courses);
app.use("/payments", payments);
app.use("/teaching", teaching);
app.use("/internships", internships);
app.use("/admin", admin);
app.use("/admin", adminExtra);
app.use("/notifications", notifications);
app.use("/student", student);
app.use("/mentor", mentor);
app.use(errorHandler);

const port = Number(process.env.PORT || 4000);
connectDb()
  .then(() => app.listen(port, () => console.log(`WeIntern API on :${port}`)))
  .catch((e) => { console.error("Could not start:", e.message); process.exit(1); });
