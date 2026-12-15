"use client";
import { useEffect, useState } from "react";
import { api } from "../../lib/api";
export default function Students() {
  const [rows, setRows] = useState<any[]>([]); const [q, setQ] = useState("");
  const load = () => api(`/admin/users?role=STUDENT&q=${encodeURIComponent(q)}`).then(setRows).catch(() => {});
  useEffect(() => { load(); }, [q]);
  async function toggle(u: any) {
    const status = u.status === "ACTIVE" ? "SUSPENDED" : "ACTIVE";
    const reason = prompt("Reason for this change?"); if (!reason) return;
    await api(`/admin/users/${u.id}/status`, { method: "PATCH", body: JSON.stringify({ status, reason }) }); load();
  }
  return (<><h1>Students</h1><input placeholder="Search name or email" value={q} onChange={e => setQ(e.target.value)} />
    <table><thead><tr><th>Name</th><th>Email</th><th>Status</th><th /></tr></thead><tbody>
      {rows.map(u => <tr key={u.id}><td>{u.name}</td><td>{u.email}</td><td>{u.status}</td>
        <td><button className={u.status === "ACTIVE" ? "d" : ""} onClick={() => toggle(u)}>{u.status === "ACTIVE" ? "Suspend" : "Restore"}</button></td></tr>)}
    </tbody></table></>);
}
