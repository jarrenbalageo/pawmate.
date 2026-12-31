import { DataTable, ListView, loadList } from "@/components/views";
import { dateTime, label } from "@/lib/format";
import type { AuditLog, Search } from "@/lib/types";

export default async function AuditLogsPage({ searchParams }: { searchParams: Search }) {
  const list = await loadList<AuditLog>("/audit-logs", searchParams, "audit", ["moderation", "verification", "staff", "account"]);
  return (
    <ListView title="Audit logs" list={list}>
      <DataTable rows={list.page.data} columns={[
        ["When", (x) => dateTime(x.created_at)],
        ["Who", (x) => x.actor],
        ["Action", (x) => <code className="text-xs">{x.action}</code>],
        ["Subject", (x) => (
          <details>
            <summary className="cursor-pointer">{x.subject_type ? label(x.subject_type) : "—"}</summary>
            <pre className="mt-1 max-w-80 text-xs whitespace-pre-wrap wrap-anywhere">{x.subject_id}{"\n"}{JSON.stringify(x.metadata, null, 1)}</pre>
          </details>
        )],
        ["Reason", (x) => <span className="block max-w-96 whitespace-normal wrap-anywhere">{x.reason ?? "—"}</span>],
      ]} />
    </ListView>
  );
}
