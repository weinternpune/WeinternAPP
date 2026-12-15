"use client";
import { useEffect, useState } from "react";
import { api } from "../lib/api";
export default function Dashboard() {
  const [s, setS] = useState<any>(null); const [err, setErr] = useState("");
  useEffect(() => { api("/admin/stats").then(setS).catch(e => setErr(e.message)); }, []);
  if (err) return <p>{err}. <a href="/login">Sign in</a></p>;
  if (!s) return <p>Loading…</p>;
  const k: [string, any][] = [["Students", s.students], ["Mentors", s.mentors], ["Mentors pending", s.pendingMentors], ["Published courses", s.courses], ["Revenue (₹)", s.revenueInr]];
  return (<><h1>Dashboard</h1><div className="grid">{k.map(([l, v]) => <div className="card" key={l}><b>{v}</b>{l}</div>)}</div></>);
}
