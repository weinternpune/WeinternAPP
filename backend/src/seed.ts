import "dotenv/config";
import bcrypt from "bcryptjs";
import mongoose from "mongoose";
import { connectDb } from "./db";
import { User, Course, Internship } from "./models";

async function main() {
  await connectDb();
  const passwordHash = await bcrypt.hash("Passw0rd!", 10);
  const mk = (email: string, name: string, role: string, extra: object = {}) =>
    User.findOneAndUpdate({ email }, { $setOnInsert: { email, name, role, passwordHash, ...extra } }, { upsert: true, new: true });
  await mk("admin@weintern.test", "Admin", "ADMIN");
  const mentor = await mk("mentor@weintern.test", "Riya Sharma", "MENTOR", { mentorStatus: "APPROVED" });
  await mk("student@weintern.test", "Aarav Kulkarni", "STUDENT", { college: "COEP Pune" });
  await mk("mentor2@weintern.test", "Neha Joshi", "MENTOR", { mentorStatus: "UNDER_REVIEW" });
  if (!(await Course.countDocuments())) {
    await Course.create([
      { title: "Full Stack Web Development", description: "React, Node and MongoDB.", category: "Web", priceInr: 4999, status: "PUBLISHED", mentor: mentor!.id },
      { title: "UI/UX Design Basics", description: "Design fundamentals.", category: "Design", priceInr: 0, status: "PUBLISHED", mentor: mentor!.id },
      { title: "Cloud with AWS", description: "Core AWS services.", category: "Cloud", priceInr: 5999, status: "REVIEW" },
    ]);
    await Internship.create({ title: "Frontend Intern", org: "Wenexa", workMode: "Remote", durationWeeks: 12, deadline: new Date(Date.now() + 30 * 864e5), published: true });
  }
  console.log("Seeded. Logins use password Passw0rd!");
}
main().catch((e) => { console.error(e.message); process.exitCode = 1; }).finally(() => mongoose.disconnect());
