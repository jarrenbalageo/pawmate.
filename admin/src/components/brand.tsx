export function BrandMark({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 48 48" className={className} aria-hidden="true">
      <ellipse cx="8" cy="18.5" rx="4.2" ry="5.4" transform="rotate(-28 8 18.5)" fill="#FAF8F4" />
      <ellipse cx="18.2" cy="10.2" rx="4.6" ry="6" transform="rotate(-12 18.2 10.2)" fill="#FAF8F4" />
      <ellipse cx="29.8" cy="10.2" rx="4.6" ry="6" transform="rotate(12 29.8 10.2)" fill="#F28B68" />
      <ellipse cx="40" cy="18.5" rx="4.2" ry="5.4" transform="rotate(28 40 18.5)" fill="#F28B68" />
      <path fill="#FAF8F4" d="M15.2 22.4c-5.4 1.6-8.4 7.2-7.2 12.4.9 4 4.4 6.6 8.4 6.2 2.2-.2 3.6-1.8 4-4.2.8-5.2-.2-11.2-5.2-14.4Z" />
      <path fill="#F28B68" d="M32.8 22.4c5.4 1.6 8.4 7.2 7.2 12.4-.9 4-4.4 6.6-8.4 6.2-2.2-.2-3.6-1.8-4-4.2-.8-5.2.2-11.2 5.2-14.4Z" />
    </svg>
  );
}

export function BrandLockup({ subtitle }: { subtitle?: string }) {
  return (
    <span className="flex items-center gap-2">
      <span className="flex size-9 items-center justify-center rounded-xl bg-primary">
        <BrandMark className="size-6" />
      </span>
      <span className="flex flex-col leading-tight">
        <span className="font-semibold tracking-tight text-primary">Pawmate</span>
        {subtitle && <span className="text-xs text-muted-foreground">{subtitle}</span>}
      </span>
    </span>
  );
}
