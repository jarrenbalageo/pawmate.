import type { Metadata } from "next";
import Link from "next/link";
import { Manrope } from "next/font/google";
import { BrandLockup } from "@/components/brand";
import "./globals.css";

const manrope = Manrope({ variable: "--font-sans", subsets: ["latin"], weight: ["400", "500", "600", "700", "800"] });

export const metadata: Metadata = {
  title: "Pawmate",
  description: "Match with care. Responsible matching for breeding partners, playmates, and companions.",
};

const navLinks = [
  ["/#modes", "Modes"],
  ["/#how", "How it works"],
  ["/#trust", "Trust"],
  ["/#faq", "FAQ"],
] as const;

const policyLinks = [
  ["/privacy", "Privacy"],
  ["/terms", "Terms"],
  ["/community", "Community"],
  ["/welfare", "Animal welfare"],
] as const;

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" className={`${manrope.variable} h-full antialiased`}>
      <body className="flex min-h-full flex-col overflow-x-hidden">
        <header className="bg-hero">
          <div className="mx-auto flex w-full max-w-6xl flex-wrap items-center justify-between gap-4 px-5 py-5">
            <BrandLockup />
            <nav aria-label="Primary" className="order-3 flex w-full flex-wrap items-center gap-x-6 gap-y-2 text-sm font-medium text-muted sm:order-2 sm:w-auto">
              {navLinks.map(([href, label]) => (
                <Link key={href} href={href} className="transition-colors hover:text-foreground">
                  {label}
                </Link>
              ))}
            </nav>
            <Link
              href="/welfare"
              className="order-2 inline-flex h-10 items-center rounded-full bg-foreground px-5 text-sm font-semibold text-white transition-colors hover:bg-primary-dark sm:order-3"
            >
              Animal welfare
            </Link>
          </div>
        </header>
        <div className="flex-1">{children}</div>
        <footer className="border-t border-border bg-background">
          <div className="mx-auto flex w-full max-w-6xl flex-col gap-4 px-5 py-8 text-sm text-muted sm:flex-row sm:items-center sm:justify-between">
            <BrandLockup />
            <nav aria-label="Footer" className="flex flex-wrap gap-x-5 gap-y-2">
              {policyLinks.map(([href, label]) => (
                <Link key={href} href={href} className="transition-colors hover:text-foreground">
                  {label}
                </Link>
              ))}
            </nav>
          </div>
        </footer>
      </body>
    </html>
  );
}
