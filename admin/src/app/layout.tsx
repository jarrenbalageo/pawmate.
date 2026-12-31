import type { Metadata } from "next";
import { Manrope } from "next/font/google";
import { Toaster } from "@/components/ui/sonner";
import "./globals.css";

const manrope = Manrope({ variable: "--font-sans", subsets: ["latin"] });

export const metadata: Metadata = { title: "Pawmate Admin", robots: { index: false, follow: false } };

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" className={`${manrope.variable} h-full antialiased`}>
      <body className="flex min-h-full flex-col bg-background">
        {children}
        <Toaster theme="light" />
      </body>
    </html>
  );
}
