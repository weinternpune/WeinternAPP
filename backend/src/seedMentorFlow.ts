import "dotenv/config";
import bcrypt from "bcryptjs";
import mongoose from "mongoose";
import { connectDb } from "./db";
import { User } from "./models";

async function main() {
  await connectDb();
  const passwordHash = await bcrypt.hash("Passw0rd!", 10);
  const set = (email: string, name: string, phone: string, mentorStatus: string) =>
    User.findOneAndUpdate({ email }, { $set: { phone, mentorStatus }, $setOnInsert: { email, name, role: "MENTOR", passwordHash } }, { upsert: true, new: true });
  await set("mentor@weintern.test", "Riya Sharma", "+919876543210", "APPROVED");
  await set("mentor2@weintern.test", "Neha Joshi", "+919876543211", "UNDER_REVIEW");
  await set("mentor3@weintern.test", "Aditi Sharma", "+919876543212", "INCOMPLETE");
  console.log("Mentor phones ready: 9876543210 (approved), 9876543211 (under review), 9876543212 (new, onboarding)");
}
main().catch((e) => { console.error(e.message); process.exitCode = 1; }).finally(() => mongoose.disconnect());
