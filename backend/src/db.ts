import mongoose from "mongoose";

// Every document sent as JSON gets `id` (string) instead of `_id`/`__v`, so the admin panel
// and Flutter apps can use item["id"].
mongoose.plugin((schema) => {
  schema.set("toJSON", {
    versionKey: false,
    transform: (_doc, ret: any) => { ret.id = ret._id?.toString(); delete ret._id; return ret; },
  });
});

export async function connectDb() {
  const uri = process.env.MONGODB_URI;
  if (!uri) throw new Error("MONGODB_URI is missing in .env");
  await mongoose.connect(uri);
  console.log("MongoDB connected");
}
