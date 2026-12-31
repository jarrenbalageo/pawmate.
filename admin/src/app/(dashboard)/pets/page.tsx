import { Actions, Panel } from "@/components/client";
import { accountLink, DataTable, Facts, ListView, loadDetail, loadList, Moderation, Open, PhotoGrid, Section, Status } from "@/components/views";
import { date, label } from "@/lib/format";
import type { Pet, PetDetail, Search } from "@/lib/types";

export default async function PetsPage({ searchParams }: { searchParams: Search }) {
  const list = await loadList<Pet>("/pets", searchParams, "moderate", ["active", "draft", "paused", "suspended"]);
  const p = await loadDetail<PetDetail>(list);
  return (
    <ListView title="Pets" list={list} panel={p && (
      <Panel title={p.name} description={[p.species, p.breed].filter(Boolean).join(" · ") || "Pet profile"} closeHref={list.href({})}>
        <Actions target={`/pets/${p.id}`} actions={p.actions} />
        <Facts items={[
          ["Status", <Status key="s" value={p.status} />], ["Owner", accountLink(p.account)], ["City", p.city],
          ["Sex", p.sex && label(p.sex)], ["Modes", p.modes.map(label).join(", ")], ["Bio", p.bio],
        ]} />
        {p.photos.length > 0 && <Section title="Photos"><PhotoGrid photos={p.photos} /></Section>}
        <Moderation related={p.related} history={p.history} />
      </Panel>
    )}>
      <DataTable rows={list.page.data} columns={[
        ["Name", (x) => <Open href={list.href({ id: x.id })}>{x.name}</Open>],
        ["Owner", (x) => x.owner],
        ["City", (x) => x.city ?? "—"],
        ["Status", (x) => <Status value={x.status} />],
        ["Created", (x) => date(x.created_at)],
      ]} />
    </ListView>
  );
}
