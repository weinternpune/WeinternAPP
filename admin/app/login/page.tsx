"use client";
import { useState } from "react";
import { api } from "../../lib/api";
export default function Login() {
  const [email, setEmail] = useState("admin@weintern.test"); const [password, setPassword] = useState(""); const [err, setErr] = useState("");
  async function go(e: React.FormEvent) {
    e.preventDefault();
    try { const r = await api("/auth/login", { method: "POST", body: JSON.stringify({ email, password, app: "admin" }) });
      localStorage.setItem("token", r.token); location.href = "/";
    } catch (x: any) { setErr(x.message); }
  }
  return (<form onSubmit={go} style={{ maxWidth: 320, display: "grid", gap: 10 }}><h1>Sign in</h1>
    <input value={email} onChange={e => setEmail(e.target.value)} aria-label="Email" />
    <input type="password" value={password} onChange={e => setPassword(e.target.value)} placeholder="Password" aria-label="Password" />
    <button>Sign in</button>{err && <p style={{ color: "var(--red)" }}>{err}</p>}</form>);
}
