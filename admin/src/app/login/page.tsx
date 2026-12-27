
"use client";

import { useState } from "react";
export default function LoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);

  const handleLogin = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();

    if (!email || !password) {
      alert("Please enter email and password");
      return;
    }

    console.log("Email:", email);
    console.log("Password:", password);
  };

  return (
    <main className={"loginContainer"}>
      <div className={"loginCard"}>
        <div className={"brand"}>
          <h1>WeIntern</h1>
          <span>ADMIN PANEL</span>
        </div>

        <div className={"heading"}>
          <h2>Welcome Back</h2>
          <p>Sign in to access your admin dashboard.</p>
        </div>

        <form onSubmit={handleLogin}>
          <div className={"formGroup"}>
            <label htmlFor="email">Email Address</label>
            <input
              id="email"
              type="email"
              placeholder="admin@we-intern.in"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>

          <div className={"formGroup"}>
            <label htmlFor="password">Password</label>

            <div className={"passwordWrapper"}>
              <input
                id="password"
                type={showPassword ? "text" : "password"}
                placeholder="Enter your password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />

              <button
                type="button"
                className={"showPassword"}
                onClick={() => setShowPassword(!showPassword)}
              >
                {showPassword ? "Hide" : "Show"}
              </button>
            </div>
          </div>

          <div className={"forgotPassword"}>
            <a href="/forgot-password">Forgot Password?</a>
          </div>

          <button type="submit" className={"loginButton"}>
            Sign In
          </button>
        </form>

        <p className={"securityNote"}>
          Secure access for authorized administrators only.
        </p>
      </div>
    </main>
  );
}

