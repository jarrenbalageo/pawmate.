import { notFound, redirect } from "next/navigation";
import { call } from "@/lib/api";
import { reportLink, UUID } from "@/lib/format";
import type { Search } from "@/lib/types";

/** Landing page for report links in email. */
export default async function OpenReport({ params, searchParams }: { params: Promise<{ id: string }>; searchParams: Search }) {
  const { id } = await params;
  if (!UUID.test(id)) notFound();
  const res = await call("/me");
  if (res.ok || res.status !== 401) redirect(reportLink(id));
  if ((await searchParams).hop) redirect(`/login?report=${id}`);

  // Browsers withhold the SameSite=Strict cookie on links from webmail, so retry from this origin.
  const next = `/open/${id}?hop=1`;
  return (
    <main className="flex flex-1 items-center justify-center p-4">
      <meta httpEquiv="refresh" content={`0;url=${next}`} />
      <a href={next} className="text-primary underline">Open report</a>
    </main>
  );
}
