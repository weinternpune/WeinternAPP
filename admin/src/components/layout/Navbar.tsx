import Link from "next/link";
import "./Navbar.css";

export default function Navbar() {
  return (
    <header className="navbar">

      {/* Logo */}
      <div className="navbar-logo">
        <Link href="/">WeIntern</Link>
      </div>

      {/* Navigation Links */}
      <nav className="navbar-links">
        <Link href="/">Home</Link>
        <Link href="/about">About</Link>
        <Link href="/courses">Courses</Link>
        <Link href="/blog">Verify Certificate</Link>
        <Link href="/contact">Contact</Link>
      </nav>

      {/* Login Button */}
      <div className="navbar-action">
        <Link href="/login" className="login-btn">
          Admin Login
        </Link>
      </div>

    </header>
  );
}