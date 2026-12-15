"use client";
import { useEffect, useState } from "react";
import { api } from "../../lib/api";
export default function Courses() {
  const [rows, setRows] = useState<any[]>([]);
  const load = () => api("/admin/courses").then(setRows).catch(() => {});
  useEffect(() => { load(); }, []);
  const set = async (id: string, status: string) => { await api(`/admin/courses/${id}/status`, { method: "PATCH", body: JSON.stringify({ status }) }); load(); };
  return (<><h1>Courses</h1><table><thead><tr><th>Title</th><th>Price</th><th>Status</th><th /></tr></thead><tbody>
    {rows.map(c => <tr key={c.id}><td>{c.title}</td><td>{c.priceInr ? `₹${c.priceInr}` : "Free"}</td><td>{c.status}</td>
      <td><button onClick={() => set(c.id, c.status === "PUBLISHED" ? "DRAFT" : "PUBLISHED")}>{c.status === "PUBLISHED" ? "Unpublish" : "Publish"}</button></td></tr>)}
  </tbody></table></>);
}
