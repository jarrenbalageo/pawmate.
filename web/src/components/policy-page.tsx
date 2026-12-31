import { policies, type PolicyId } from "@/lib/policies";

export function PolicyPage({ id }: { id: PolicyId }) {
  const policy = policies[id];
  return (
    <main className="mx-auto w-full max-w-2xl px-5 py-8">
      <h1 className="text-3xl font-bold tracking-tight">{policy.title}</h1>
      <p className="mt-3 rounded-2xl bg-accent-soft px-4 py-3 text-sm text-accent-ink">
        Draft summary. The final policy is still under review.
      </p>
      <div className="mt-6 flex flex-col gap-3">
        {policy.sections.map(([heading, body]) => (
          <section key={heading} className="rounded-3xl border border-border bg-card p-5">
            <h2 className="font-semibold">{heading}</h2>
            <p className="mt-2 text-sm leading-6 text-muted">{body}</p>
          </section>
        ))}
      </div>
    </main>
  );
}
