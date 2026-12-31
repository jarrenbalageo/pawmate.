import Link from "next/link";

export function BrandMark({ className, tone = "#FAF8F4" }: { className?: string; tone?: string }) {
  return (
    <svg viewBox="0 0 48 48" className={className} aria-hidden="true">
      <ellipse cx="8" cy="18.5" rx="4.2" ry="5.4" transform="rotate(-28 8 18.5)" fill={tone} />
      <ellipse cx="18.2" cy="10.2" rx="4.6" ry="6" transform="rotate(-12 18.2 10.2)" fill={tone} />
      <ellipse cx="29.8" cy="10.2" rx="4.6" ry="6" transform="rotate(12 29.8 10.2)" fill="#F28B68" />
      <ellipse cx="40" cy="18.5" rx="4.2" ry="5.4" transform="rotate(28 40 18.5)" fill="#F28B68" />
      <path fill={tone} d="M15.2 22.4c-5.4 1.6-8.4 7.2-7.2 12.4.9 4 4.4 6.6 8.4 6.2 2.2-.2 3.6-1.8 4-4.2.8-5.2-.2-11.2-5.2-14.4Z" />
      <path fill="#F28B68" d="M32.8 22.4c5.4 1.6 8.4 7.2 7.2 12.4-.9 4-4.4 6.6-8.4 6.2-2.2-.2-3.6-1.8-4-4.2-.8-5.2.2-11.2 5.2-14.4Z" />
    </svg>
  );
}

export function BrandLockup() {
  return (
    <Link href="/" className="flex items-center gap-2 text-primary-dark">
      <span className="flex size-10 items-center justify-center rounded-2xl bg-primary">
        <BrandMark className="size-7" />
      </span>
      <span className="text-lg font-bold tracking-tight">Pawmate</span>
    </Link>
  );
}
