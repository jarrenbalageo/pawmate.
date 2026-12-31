import { Actions, Panel } from "@/components/client";
import { DataTable, Facts, ListView, loadDetail, loadList, Moderation, Open, petLink, Section, Status } from "@/components/views";
import { date, label } from "@/lib/format";
import type { Account, AccountDetail, Search } from "@/lib/types";

export default async function AccountsPage({ searchParams }: { searchParams: Search }) {
  const list = await loadList<Account>("/accounts", searchParams, "moderate", ["active", "suspended", "banned"]);
  const a = await loadDetail<AccountDetail>(list);
  return (
    <ListView title="Accounts" list={list} panel={a && (
      <Panel title={a.name ?? a.email} description={a.email} closeHref={list.href({})}>
        <Actions target={`/accounts/${a.id}`} actions={a.actions} />
        <Facts items={[["Status", <Status key="s" value={a.status} />], ["Role", label(a.role)], ["City", a.city], ["Joined", date(a.created_at)]]} />
        {a.pets.length > 0 && <Section title="Pets">{a.pets.map((p) => <div key={p.id}>{petLink(p)}</div>)}</Section>}
        <Moderation related={a.related} history={a.history} />
      </Panel>
    )}>
      <DataTable rows={list.page.data} columns={[
        ["Name", (x) => <Open href={list.href({ id: x.id })}>{x.name ?? "No profile"}</Open>],
        ["Email", (x) => x.email],
        ["Role", (x) => label(x.role)],
        ["Status", (x) => <Status value={x.status} />],
        ["Joined", (x) => date(x.created_at)],
      ]} />
    </ListView>
  );
}
