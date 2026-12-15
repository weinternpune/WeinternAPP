import { Enrollment } from "../models";
// Call before serving any lesson, file or media URL.
export async function hasAccess(userId: string, courseId: string) {
  return !!(await Enrollment.exists({ user: userId, course: courseId }));
}
