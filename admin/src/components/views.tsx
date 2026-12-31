import type { ReactNode } from "react";
import Link from "next/link";
import { InboxIcon } from "lucide-react";
import { Actions, Filters } from "@/components/client";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Empty, EmptyHeader, EmptyMedia, EmptyTitle } from "@/components/ui/empty";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { call, load } from "@/lib/api";
import { date, dateTime, label } from "@/lib/format";
import type { Account, History, Page, Permission, Pet, Photo, Report, Search } from "@/lib/types";
import { requirePermission } from "@/lib/api";

export type List<T> = {
  path: string; q: string; status: string; statuses: string[]; page: Page<T>; id: string | null;
  href: (change: Record<string, string | number | null>) => string;
};

/** Reads list state from the URL and fetches that page. */
export async function loadList<T>(path: string, search: Search, permission: Permission, statuses: string[], fallback = ""): Promise<List<T>> {
  await requirePermission(permission);
  const raw = await search;
  const one = (k: string) => (typeof raw[k] === "string" ? (raw[k] as string) : "");
  const q = one("q").trim().slice(0, 100);
  const chosen = one("status");
  const status = chosen === "all" ? "" : statuses.includes(chosen) ? chosen : fallback;
  const n = Math.min(Math.max(parseInt(one("page")) || 1, 1), 10000);
  const query = new URLSearchParams({ page: String(n), ...(q && { q }), ...(status && { status }) });
  const page = await load<Page<T>>(`${path}?${query}`);

  const href = (change: Record<string, string | number | null>) => {
    const next = new URLSearchParams();
    const state: Record<string, string | number | null> = { q, status: status || (fallback ? "all" : ""), page: n > 1 ? n : null, ...change };
    for (const [k, v] of Object.entries(state)) if (v) next.set(k, String(v));
    return next.size ? `${path}?${next}` : path;
  };
  const id = one("id");
  return { path, q, status, statuses, page, href, id: /^[0-9a-f-]{36}$/.test(id) ? id : null };
}

/** A stale or deleted item closes quietly instead of failing the whole page. */
export async function loadDetail<T>(list: List<unknown>): Promise<T | null> {
  if (!list.id) return null;
  const res = await call<{ data: T }>(`${list.path}/${list.id}`);
  if (res.ok) return res.data.data;
  if (res.status === 404) return null;
  return (await load<{ data: T }>(`${list.path}/${list.id}`)).data;
}

export function ListView<T>({ title, list, children, panel }: { title: string; list: List<T>; children: ReactNode; panel?: ReactNode }) {
  const { page, last_page, total } = list.page.meta;
  return (
    <div className="flex flex-col gap-4">
      <h1 className="text-2xl font-semibold tracking-tight">{title}</h1>
      <Filters path={list.path} q={list.q} status={list.status} statuses={list.statuses} />
      {list.page.data.length ? children : (
        <Empty className="border">
          <EmptyHeader>
            <EmptyMedia variant="icon"><InboxIcon /></EmptyMedia>
            <EmptyTitle>Nothing here</EmptyTitle>
          </EmptyHeader>
        </Empty>
      )}
      <div className="flex items-center justify-between gap-2 text-sm text-muted-foreground">
        <span>{total} total</span>
        {(last_page > 1 || page > 1) && (
          <div className="flex items-center gap-2">
            <PageLink href={page > 1 ? list.href({ page: page - 1 }) : null}>Previous</PageLink>
            <span>{page} / {last_page}</span>
            <PageLink href={page < last_page ? list.href({ page: page + 1 }) : null}>Next</PageLink>
          </div>
        )}
      </div>
      {panel}
    </div>
  );
}

function PageLink({ href, children }: { href: string | null; children: ReactNode }) {
  return href
    ? <Button asChild variant="outline" size="sm"><Link href={href}>{children}</Link></Button>
    : <Button variant="outline" size="sm" disabled>{children}</Button>;
}

export function DataTable<T extends { id: string | number }>({ rows, columns }: {
  rows: T[]; columns: [string, (row: T) => ReactNode][];
}) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>{columns.map(([h]) => <TableHead key={h}>{h}</TableHead>)}</TableRow>
        </TableHeader>
        <TableBody>
          {rows.map((r) => (
            <TableRow key={r.id}>{columns.map(([h, cell]) => <TableCell key={h}>{cell(r)}</TableCell>)}</TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}

export function Open({ href, children }: { href: string; children: ReactNode }) {
  return <Link href={href} scroll={false} prefetch={false} className="font-medium text-primary underline-offset-4 hover:underline">{children}</Link>;
}

const GOOD = ["active", "verified", "approved", "resolved"];
const BAD = ["urgent", "banned", "suspended", "rejected", "revoked"];

export function Status({ value }: { value: string }) {
  return <Badge variant={GOOD.includes(value) ? "default" : BAD.includes(value) ? "destructive" : "secondary"}>{label(value)}</Badge>;
}

export function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <section className="flex flex-col gap-2">
      <h3 className="font-semibold">{title}</h3>
      {children}
    </section>
  );
}

export function Facts({ items }: { items: [string, ReactNode][] }) {
  return (
    <dl className="grid grid-cols-[8rem_1fr] gap-x-4 gap-y-2">
      {items.map(([k, v]) => (
        <div key={k} className="contents">
          <dt className="text-muted-foreground">{k}</dt>
          <dd className="min-w-0 whitespace-pre-wrap wrap-anywhere">{v || "—"}</dd>
        </div>
      ))}
    </dl>
  );
}

export const accountLink = (a: Account) => (
  <span className="flex flex-wrap items-center gap-2">
    <Open href={`/accounts?id=${a.id}`}>{a.name ?? a.email}</Open>
    {a.status !== "active" && <Status value={a.status} />}
  </span>
);
export const petLink = (p: Pet) => (
  <span className="flex flex-wrap items-center gap-2">
    <Open href={`/pets?id=${p.id}`}>{p.name}</Open>
    <Status value={p.status} />
  </span>
);

export function Moderation({ related, history }: { related: Report[]; history: History[] }) {
  return (
    <>
      {related.length > 0 && (
        <Section title="Reports">
          <ul className="flex flex-col gap-2">
            {related.map((r) => (
              <li key={r.id} className="flex flex-wrap items-center gap-2">
                <Open href={`/reports?status=all&id=${r.id}`}>{label(r.reason)}</Open>
                <Status value={r.status} />
                <span className="text-muted-foreground">{date(r.created_at)}</span>
              </li>
            ))}
          </ul>
        </Section>
      )}
      {history.length > 0 && (
        <Section title="History">
          <ul className="flex flex-col gap-3">
            {history.map((h) => (
              <li key={h.id}>
                <p className="font-medium">{label(h.action)}</p>
                <p className="wrap-anywhere">{h.reason}</p>
                <p className="text-xs text-muted-foreground">{h.moderator ?? "Deleted account"} · {dateTime(h.created_at)}</p>
              </li>
            ))}
          </ul>
        </Section>
      )}
    </>
  );
}

/** Private files skip next/image, whose optimizer would cache them. */
export function PrivateImage({ url, alt, thumb }: { url: string; alt: string; thumb?: boolean }) {
  return (
    <a href={`/files${url}`} target="_blank" rel="noreferrer">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={`/files${url}${thumb ? "?size=thumb" : ""}`} alt={alt} loading="lazy"
        className={thumb ? "aspect-square w-full rounded-md bg-muted object-cover" : "w-full rounded-md bg-muted"} />
    </a>
  );
}

export function PhotoGrid({ photos }: { photos: Photo[] }) {
  return (
    <div className="grid grid-cols-[repeat(auto-fill,minmax(11rem,1fr))] gap-4">
      {photos.map((p) => (
        <div key={p.id} className="flex flex-col items-start gap-2">
          <div className="w-full"><PrivateImage url={p.url} alt={`Photo of ${p.pet?.name ?? "this pet"}`} thumb /></div>
          <div className="flex flex-wrap items-center gap-2 text-sm">
            {p.pet && <Open href={`/pets?id=${p.pet.id}`}>{p.pet.name}</Open>}
            {p.owner && <span className="text-muted-foreground">{p.owner}</span>}
            <Status value={p.status} />
          </div>
          <Actions target={`/photos/${p.id}`} actions={p.actions} />
        </div>
      ))}
    </div>
  );
}
