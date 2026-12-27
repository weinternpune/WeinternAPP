import "dotenv/config";
import bcrypt from "bcryptjs";
import mongoose from "mongoose";
import { connectDb } from "./db";
import { User, Course, Enrollment } from "./models";

const PASSWORD = "Passw0rd!";

async function main() {
  await connectDb();
  const passwordHash = await bcrypt.hash(PASSWORD, 10);
  const up = (email: string, name: string, role: string, phone: string, extra: Record<string, unknown> = {}) =>
    User.findOneAndUpdate({ email }, { $set: { name, role, phone, passwordHash, status: "ACTIVE", phoneVerified: true, ...extra } }, { upsert: true, new: true });

  await up("admin@weintern.test", "Admin", "ADMIN", "+919000000001");
  await up("mentor@weintern.test", "Riya Sharma", "MENTOR", "+919876543210", { mentorStatus: "APPROVED" });
  await up("mentor2@weintern.test", "Neha Joshi", "MENTOR", "+919876543211", { mentorStatus: "UNDER_REVIEW" });
  await up("mentor3@weintern.test", "Aditi Sharma", "MENTOR", "+919876543212", { mentorStatus: "INCOMPLETE" });
  const s1 = await up("student@weintern.test", "Aarav Kulkarni", "STUDENT", "+919123456780", { onboarded: true });
  const s2 = await up("student2@weintern.test", "Priya Verma", "STUDENT", "+919123456781", { onboarded: true });
  await up("student3@weintern.test", "Rohan Das", "STUDENT", "+919123456782", { onboarded: false });

  // put the two ready students into the free published courses so their Home is not empty
  for (const c of await Course.find({ status: "PUBLISHED", priceInr: 0 })) {
    for (const s of [s1, s2]) await Enrollment.findOneAndUpdate({ user: s.id, course: c.id }, { $setOnInsert: { user: s.id, course: c.id } }, { upsert: true });
  }
  console.log("\nAccounts are ready. Password for all: " + PASSWORD + "\n");
}
main().catch((e) => { console.error(e.message); process.exitCode = 1; }).finally(() => mongoose.disconnect());
