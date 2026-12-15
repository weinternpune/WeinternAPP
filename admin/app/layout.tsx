import "./globals.css";
import Link from "next/link";
export const metadata = { title: "WeIntern Admin" };
export default function Root({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en"><body><div className="shell">
      <nav className="side">
        <h2 style={{ color: "#fff", margin: "0 8px 16px" }}>WeIntern Admin</h2>
        <Link href="/">Dashboard</Link><Link href="/students">Students</Link>
        <Link href="/mentors">Mentors</Link><Link href="/courses">Courses</Link>
      </nav>
      <main className="main">{children}</main>
    </div></body></html>
  );
}
