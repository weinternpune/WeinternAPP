import "dotenv/config";
import mongoose from "mongoose";
import { connectDb } from "./db";
import { User, Course, Enrollment, LiveSession, Assignment, Submission } from "./models";

async function main() {
  await connectDb();
  const mentor = await User.findOne({ email: "mentor@weintern.test" });
  const student = await User.findOne({ email: "student@weintern.test" });
  if (!mentor || !student) throw new Error("Run `npm run seed` first");
  const courses = await Course.find({ mentor: mentor.id, status: "PUBLISHED" });
  if (!courses.length) throw new Error("No published course for the mentor. Run `npm run seed` first");
  for (const c of courses) {
    await Enrollment.findOneAndUpdate({ user: student.id, course: c.id }, { $setOnInsert: { user: student.id, course: c.id } }, { upsert: true });
  }
  const c = courses[0];
  const at = (hoursFromNow: number) => { const d = new Date(Date.now() + hoursFromNow * 3600_000); d.setMinutes(0, 0, 0); return d; };
  await LiveSession.deleteMany({ meetingUrl: /meet\.example\.com\/demo/ });
  await LiveSession.create([
    { course: c.id, topic: "React JS", startsAt: at(1), endsAt: at(2), meetingUrl: "https://meet.example.com/demo/1" },
    { course: c.id, topic: "Node.js APIs", startsAt: at(3), endsAt: at(4), meetingUrl: "https://meet.example.com/demo/2" },
    { course: c.id, topic: "MongoDB basics", startsAt: at(26), endsAt: at(27), meetingUrl: "https://meet.example.com/demo/3" },
  ]);
  let a = await Assignment.findOne({ course: c.id });
  if (!a) a = await Assignment.create({ course: c.id, title: "Build a REST API", instructions: "Share your GitHub link.", dueAt: new Date(Date.now() + 3 * 864e5) });
  if (!(await Submission.countDocuments({ assignment: a.id }))) {
    await Submission.create([1, 2, 3, 4].map((n) => ({ assignment: a!.id, student: student.id, linkUrl: `https://github.com/demo/repo${n}` })));
  }
  console.log("Demo data ready for mentor@weintern.test");
}
main().catch((e) => { console.error(e.message); process.exitCode = 1; }).finally(() => mongoose.disconnect());
