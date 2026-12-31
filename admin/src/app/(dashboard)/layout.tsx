import type { ReactNode } from "react";
import { LogOutIcon } from "lucide-react";
import { logout } from "@/app/actions";
import { BrandLockup } from "@/components/brand";
import { Nav } from "@/components/client";
import { Button } from "@/components/ui/button";
import { currentStaff } from "@/lib/api";
import { label } from "@/lib/format";
import type { Permission } from "@/lib/types";

const NAV: { href: string; title: string; needs?: Permission }[] = [
  { href: "/", title: "Overview" },
  { href: "/reports", title: "Reports", needs: "moderate" },
  { href: "/verifications", title: "Verifications", needs: "verify" },
  { href: "/photos", title: "Photos", needs: "moderate" },
  { href: "/accounts", title: "Accounts", needs: "moderate" },
  { href: "/pets", title: "Pets", needs: "moderate" },
  { href: "/audit-logs", title: "Audit logs", needs: "audit" },
];

export default async function DashboardLayout({ children }: { children: ReactNode }) {
  const staff = await currentStaff();
  const items = NAV.filter((i) => !i.needs || staff.permissions.includes(i.needs)).map(({ href, title }) => ({ href, title }));
  return (
    <div className="flex flex-1 flex-col md:flex-row">
      <aside className="flex flex-col gap-3 border-b bg-card p-3 md:sticky md:top-0 md:h-screen md:w-60 md:shrink-0 md:gap-6 md:border-r md:border-b-0 md:p-4">
        <div className="flex items-center justify-between gap-2 md:flex-col md:items-stretch">
          <div className="px-1"><BrandLockup subtitle="Admin" /></div>
          <form action={logout} className="md:hidden">
            <Button variant="ghost" size="icon" aria-label="Log out"><LogOutIcon /></Button>
          </form>
        </div>
        <Nav items={items} />
        <form action={logout} className="mt-auto hidden flex-col gap-2 md:flex">
          <div className="px-2 text-sm">
            <p className="truncate">{staff.email}</p>
            <p className="text-muted-foreground">{label(staff.role)}</p>
          </div>
          <Button variant="outline"><LogOutIcon data-icon="inline-start" />Log out</Button>
        </form>
      </aside>
      <main className="min-w-0 flex-1 p-4 md:p-8">{children}</main>
    </div>
  );
}
