import { Actions, Panel } from "@/components/client";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { DataTable, Facts, ListView, loadDetail, loadList, Open, PrivateImage, Section, Status } from "@/components/views";
import { date, dateTime, label } from "@/lib/format";
import type { Search, Verification, VerificationDetail } from "@/lib/types";

export default async function VerificationsPage({ searchParams }: { searchParams: Search }) {
  const list = await loadList<Verification>("/verifications", searchParams, "verify", ["open", "verified", "rejected", "revoked", "expired"], "open");
  const v = await loadDetail<VerificationDetail>(list);
  return (
    <ListView title="Verifications" list={list} panel={v && (
      <Panel wide title={v.record} description={`${v.pet_name} · requested ${dateTime(v.created_at)}`} closeHref={list.href({})}>
        <Actions target={`/verifications/${v.id}`} actions={v.actions} />
        {!v.current && (
          <Alert><AlertDescription>This request is closed to review. The record changed, a newer request exists, or the owner withdrew consent.</AlertDescription></Alert>
        )}
        <div className="grid gap-6 md:grid-cols-2">
          <div className="flex flex-col gap-6">
            <Facts items={[
              ["Status", <Status key="s" value={v.status} />], ["Type", label(v.record_type)], ["Date", date(v.recorded_on)],
              ["Issuer", v.issuer], ["Notes", v.notes], ["Owner", v.owner], ["Scope", v.scope],
            ]} />
            {v.decided_at && (
              <Section title="Decision">
                <Facts items={[["Reason", v.reason], ["Reviewer", v.reviewer], ["Decided", dateTime(v.decided_at)], ["Expires", date(v.expires_at)]]} />
              </Section>
            )}
          </div>
          {v.documents.length > 0 && (
            <Section title="Documents">
              {v.documents.map((d, i) => <PrivateImage key={d.id} url={d.url} alt={`Document ${i + 1}`} />)}
            </Section>
          )}
        </div>
      </Panel>
    )}>
      <DataTable rows={list.page.data} columns={[
        ["Record", (x) => <Open href={list.href({ id: x.id })}>{x.record}</Open>],
        ["Pet", (x) => x.pet_name],
        ["Owner", (x) => x.owner ?? "—"],
        ["Status", (x) => <Status value={x.status} />],
        ["Requested", (x) => date(x.created_at)],
      ]} />
    </ListView>
  );
}
