"use client";
import { useEffect, useState } from "react";
import { api } from "../../lib/api";
export default function Mentors() {
  const [rows, setRows] = useState<any[]>([]);
  const load = () => api("/admin/users?role=MENTOR").then(setRows).catch(() => {});
  useEffect(() => { load(); }, []);
  const decide = async (id: string, decision: string) => { await api(`/admin/mentors/${id}/verify`, { method: "PATCH", body: JSON.stringify({ decision }) }); load(); };
  return (<><h1>Mentor verification</h1><table><thead><tr><th>Name</th><th>Email</th><th>Status</th><th /></tr></thead><tbody>
    {rows.map(m => <tr key={m.id}><td>{m.name}</td><td>{m.email}</td><td>{m.mentorStatus}</td>
      <td>{m.mentorStatus !== "APPROVED" && <><button onClick={() => decide(m.id, "APPROVED")}>Approve</button><button className="d" onClick={() => decide(m.id, "REJECTED")}>Reject</button></>}</td></tr>)}
  </tbody></table></>);
}
