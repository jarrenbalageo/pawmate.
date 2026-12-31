import Link from "next/link";
import { Card, CardContent, CardDescription, CardHeader } from "@/components/ui/card";
import { get } from "@/lib/api";
import type { Overview } from "@/lib/types";

const CARDS: Record<keyof Overview, [string, string]> = {
  urgent_reports: ["Urgent reports", "/reports?status=urgent"],
  open_reports: ["Open reports", "/reports?status=open"],
  pending_verifications: ["Pending verifications", "/verifications?status=open"],
  pending_photos: ["Pending photos", "/photos?status=pending"],
};

export default async function OverviewPage() {
  const counts = await get<Overview>("/overview");
  return (
    <div className="flex flex-col gap-4">
      <h1 className="text-2xl font-semibold tracking-tight">Overview</h1>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {(Object.keys(CARDS) as (keyof Overview)[]).filter((k) => k in counts).map((k) => (
          <Link key={k} href={CARDS[k][1]} className="rounded-xl outline-offset-2 hover:opacity-80">
            <Card>
              <CardHeader><CardDescription>{CARDS[k][0]}</CardDescription></CardHeader>
              <CardContent className="text-3xl font-semibold tabular-nums">{counts[k]}</CardContent>
            </Card>
          </Link>
        ))}
      </div>
    </div>
  );
}
