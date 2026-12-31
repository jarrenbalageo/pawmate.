import { Actions, Panel } from "@/components/client";
import { accountLink, DataTable, Facts, ListView, loadDetail, loadList, Moderation, Open, petLink, Section, Status } from "@/components/views";
import { date, dateTime, label } from "@/lib/format";
import type { Report, ReportDetail, Search } from "@/lib/types";

export default async function ReportsPage({ searchParams }: { searchParams: Search }) {
  const list = await loadList<Report>("/reports", searchParams, "moderate", ["open", "urgent", "resolved", "dismissed"], "open");
  const r = await loadDetail<ReportDetail>(list);
  return (
    <ListView title="Reports" list={list} panel={r && (
      <Panel title={label(r.reason)} description={`${label(r.subject_type)} reported ${dateTime(r.created_at)}`} closeHref={list.href({})}>
        <div className="flex gap-2"><Status value={r.status} />{r.priority === "urgent" && <Status value="urgent" />}</div>
        <Actions target={`/reports/${r.id}`} actions={r.actions} />
        <Facts items={[
          ["Owner", r.account ? accountLink(r.account) : `${r.owner_name ?? "Unknown"} (deleted)`],
          ["Pet", r.pet ? petLink(r.pet) : `${r.pet_name ?? "Unknown"} (deleted)`],
          ["Reported by", r.reporter ?? "Deleted account"],
          ["Details", r.details],
        ]} />
        <Section title="Saved evidence">
          <Facts items={[
            ...(r.evidence.message ? [["Message", r.evidence.message], ["Sent", dateTime(r.evidence.sent_at ?? null)]] as [string, string][] : []),
            ["Pet bio", r.evidence.pet_bio],
          ]} />
        </Section>
        <Moderation related={r.related} history={r.history} />
      </Panel>
    )}>
      <DataTable rows={list.page.data} columns={[
        ["Reason", (x) => <Open href={list.href({ id: x.id })}>{label(x.reason)}</Open>],
        ["Priority", (x) => <Status value={x.priority} />],
        ["Reported", (x) => `${x.owner_name ?? "Unknown"} · ${x.pet_name ?? "Unknown"}`],
        ["Type", (x) => label(x.subject_type)],
        ["Status", (x) => <Status value={x.status} />],
        ["Date", (x) => date(x.created_at)],
      ]} />
    </ListView>
  );
}
