"use client";

import { useState, useTransition, type ReactNode } from "react";
import Link from "next/link";
import Form from "next/form";
import { usePathname, useRouter } from "next/navigation";
import { toast } from "sonner";
import { SearchIcon } from "lucide-react";
import { decide } from "@/app/actions";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Field, FieldDescription, FieldGroup, FieldLabel } from "@/components/ui/field";
import { Input } from "@/components/ui/input";
import { NativeSelect, NativeSelectOption } from "@/components/ui/native-select";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Spinner } from "@/components/ui/spinner";
import { Textarea } from "@/components/ui/textarea";
import { label } from "@/lib/format";

export function Nav({ items }: { items: { href: string; title: string }[] }) {
  const path = usePathname();
  return (
    <nav aria-label="Main" className="flex flex-wrap gap-1 md:flex-col md:flex-nowrap">
      {items.map((i) => (
        <Button key={i.href} asChild variant={path === i.href ? "secondary" : "ghost"} className="justify-start aria-[current=page]:font-semibold">
          <Link href={i.href} aria-current={path === i.href ? "page" : undefined}>{i.title}</Link>
        </Button>
      ))}
    </nav>
  );
}

export function Filters({ path, q, status, statuses }: { path: string; q: string; status: string; statuses: string[] }) {
  return (
    <Form action={path} role="search" className="flex flex-wrap gap-2" key={`${q}|${status}`}>
      <Input name="q" type="search" defaultValue={q} maxLength={100} placeholder="Search" aria-label="Search" className="w-full sm:w-64" />
      <NativeSelect name="status" defaultValue={status || "all"} aria-label="Filter" onChange={(e) => e.currentTarget.form?.requestSubmit()}>
        <NativeSelectOption value="all">All</NativeSelectOption>
        {statuses.map((s) => <NativeSelectOption key={s} value={s}>{label(s)}</NativeSelectOption>)}
      </NativeSelect>
      <Button type="submit" variant="outline"><SearchIcon data-icon="inline-start" />Search</Button>
    </Form>
  );
}

export function Panel({ title, description, closeHref, wide, children }: {
  title: string; description: string; closeHref: string; wide?: boolean; children: ReactNode;
}) {
  const router = useRouter();
  return (
    <Sheet open onOpenChange={(open) => !open && router.push(closeHref, { scroll: false })}>
      <SheetContent className={`overflow-y-auto data-[side=right]:w-full ${wide ? "data-[side=right]:sm:max-w-3xl" : "data-[side=right]:sm:max-w-xl"}`}>
        <SheetHeader className="pr-12">
          <SheetTitle>{title}</SheetTitle>
          <SheetDescription>{description}</SheetDescription>
        </SheetHeader>
        <div className="flex flex-col gap-6 px-4 pb-6">{children}</div>
      </SheetContent>
    </Sheet>
  );
}

const ACTIONS: Record<string, { title: string; effect: string; danger?: boolean; preset?: string }> = {
  dismiss: { title: "Dismiss", effect: "Closes the report without taking action." },
  suspend_pet: { title: "Suspend pet", effect: "Hides this pet from Discover and its matches.", danger: true },
  suspend_account: { title: "Suspend account", effect: "Signs this owner out and hides their pets.", danger: true },
  ban_account: { title: "Ban account", effect: "Permanently blocks this owner and hides their pets.", danger: true },
  restore: { title: "Restore", effect: "Lifts the restriction. A restored pet comes back paused." },
  approve_photo: { title: "Approve", effect: "Shows this photo in Discover.", preset: "Meets photo guidelines." },
  reject_photo: { title: "Reject", effect: "Hides this photo. A pet left with no photos returns to draft.", danger: true },
  verified: { title: "Approve", effect: "Marks this record as professionally verified." },
  rejected: { title: "Reject", effect: "The owner sees your reason and can try again.", danger: true },
  revoked: { title: "Revoke", effect: "Removes the verified badge. The owner sees your reason.", danger: true },
};

export function Actions({ target, actions }: { target: string; actions: string[] }) {
  const [action, setAction] = useState<string | null>(null);
  const [reason, setReason] = useState("");
  const [expires, setExpires] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, start] = useTransition();
  const current = action ? ACTIONS[action] : null;

  const open = (a: string) => {
    setAction(a);
    setReason(ACTIONS[a].preset ?? "");
    setExpires("");
    setError(null);
  };
  const submit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!action || !current) return;
    start(async () => {
      try {
        const failure = await decide(target, action, reason, expires);
        if (failure) return setError(failure);
        setAction(null);
        toast.success(`${current.title}: done`);
      } catch (err) {
        console.error("[decide]", err);
        setError("Couldn’t save that. Try again.");
      }
    });
  };

  if (actions.length === 0 && !action) return null;
  return (
    <div className="flex flex-wrap gap-2">
      {actions.map((a) => (
        <Button key={a} variant={ACTIONS[a].danger ? "destructive" : "outline"} onClick={() => open(a)}>{ACTIONS[a].title}</Button>
      ))}
      <Dialog open={!!action} onOpenChange={(o) => !o && !pending && setAction(null)}>
        <DialogContent>
          <form onSubmit={submit} className="flex flex-col gap-4">
            <DialogHeader>
              <DialogTitle>{current?.title}?</DialogTitle>
              <DialogDescription>{current?.effect}</DialogDescription>
            </DialogHeader>
            <FieldGroup>
              <Field>
                <FieldLabel htmlFor="reason">Reason</FieldLabel>
                <Textarea id="reason" required maxLength={1000} value={reason} onChange={(e) => setReason(e.target.value)} />
                <FieldDescription>
                  {target.startsWith("/verifications") && action !== "verified" ? "Shown to the owner and kept in the audit log." : "Kept in the audit log."}
                </FieldDescription>
              </Field>
              {action === "verified" && (
                <Field>
                  <FieldLabel htmlFor="expires">Expires on (optional)</FieldLabel>
                  <Input id="expires" type="date" value={expires} onChange={(e) => setExpires(e.target.value)} />
                </Field>
              )}
            </FieldGroup>
            {error && <Alert variant="destructive"><AlertDescription>{error}</AlertDescription></Alert>}
            <DialogFooter>
              <Button type="button" variant="outline" disabled={pending} onClick={() => setAction(null)}>Cancel</Button>
              <Button type="submit" variant={current?.danger ? "destructive" : "default"} disabled={pending || !reason.trim()}>
                {pending && <Spinner data-icon="inline-start" />}
                Confirm
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  );
}
