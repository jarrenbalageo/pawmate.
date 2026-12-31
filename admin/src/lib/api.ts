import { cache } from "react";
import { cookies } from "next/headers";
import { notFound, redirect } from "next/navigation";
import type { Permission, Staff } from "./types";

export const SESSION = "pawmate_admin";
const BASE = `${process.env.API_URL ?? "http://127.0.0.1:8000/api/v1"}/admin`;

export type Result<T> = { ok: true; data: T } | { ok: false; status: number; message: string };

export async function request(path: string, init: { method?: string; body?: unknown } = {}): Promise<Response> {
  const token = (await cookies()).get(SESSION)?.value;
  try {
    return await fetch(BASE + path, {
      method: init.method ?? "GET",
      cache: "no-store",
      redirect: "error",
      signal: AbortSignal.timeout(15000),
      headers: {
        Accept: "application/json",
        ...(init.body ? { "Content-Type": "application/json" } : {}),
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: init.body ? JSON.stringify(init.body) : undefined,
    });
  } catch (error) {
    console.error(`[api] ${init.method ?? "GET"} ${path.split("?")[0]} failed`, error);
    return Response.json({ error: { message: "Can’t reach the Pawmate API. Try again shortly." } }, { status: 503 });
  }
}

export async function call<T>(path: string, init?: { method?: string; body?: unknown }): Promise<Result<T>> {
  const res = await request(path, init);
  if (res.status === 204) return { ok: true, data: undefined as T };
  try {
    const json = await res.json();
    if (res.ok) return { ok: true, data: json as T };
    const field = Object.values(json.error?.fields ?? {})[0] as string | undefined;
    return { ok: false, status: res.status, message: field ?? json.error?.message ?? "Something went wrong." };
  } catch (error) {
    console.error(`[api] unreadable response (${res.status})`, error);
    return { ok: false, status: res.status, message: "Something went wrong. Try again shortly." };
  }
}

/** For pages: expired sessions go to login and other failures reach the error boundary. */
export async function load<T>(path: string): Promise<T> {
  const res = await call<T>(path);
  if (res.ok) return res.data;
  if (res.status === 401) redirect("/login");
  if (res.status === 404) notFound();
  throw new Error(res.message);
}

export const get = async <T,>(path: string) => (await load<{ data: T }>(path)).data;

export const currentStaff = cache(() => get<Staff>("/me"));

export async function requirePermission(permission: Permission) {
  if (!(await currentStaff()).permissions.includes(permission)) redirect("/");
}
