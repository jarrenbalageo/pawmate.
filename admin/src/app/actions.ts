"use server";

import { refresh } from "next/cache";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { call, SESSION } from "@/lib/api";
import { reportLink } from "@/lib/format";

const TARGET = /^\/(reports|accounts|pets|photos|verifications)\/[0-9a-f-]{36}$/;

export async function login(_: string | null, form: FormData): Promise<string | null> {
  const res = await call<{ data: { token: string; expires_at: string } }>("/login", {
    method: "POST",
    body: { email: form.get("email"), password: form.get("password") },
  });
  if (!res.ok) return res.message;
  (await cookies()).set(SESSION, res.data.data.token, {
    httpOnly: true,
    sameSite: "strict",
    secure: process.env.NODE_ENV === "production",
    expires: new Date(res.data.data.expires_at),
    path: "/",
  });
  redirect(reportLink(form.get("report")));
}

export async function logout() {
  await call("/logout", { method: "POST" });
  (await cookies()).delete(SESSION);
  redirect("/login");
}

/** Returns an error message, or null on success. */
export async function decide(target: string, action: string, reason: string, expires?: string): Promise<string | null> {
  if (!TARGET.test(target)) return "Unknown action.";
  const res = await call(target, { method: "PATCH", body: { action, reason, expires: expires || null } });
  if (!res.ok && res.status === 401) redirect("/login");
  refresh();
  return res.ok ? null : res.message;
}
