import { request } from "@/lib/api";

const ALLOWED = /^(photos\/[0-9a-f-]{36}\/file|verifications\/[0-9a-f-]{36}\/documents\/[0-9a-f-]{36})$/;

export async function GET(req: Request, { params }: { params: Promise<{ path: string[] }> }) {
  const path = (await params).path.join("/");
  if (!ALLOWED.test(path)) return new Response(null, { status: 404 });
  const thumb = new URL(req.url).searchParams.get("size") === "thumb" ? "?size=thumb" : "";
  const res = await request(`/${path}${thumb}`);
  if (!res.ok) return new Response(null, { status: res.status });
  return new Response(res.body, {
    headers: { "Content-Type": "image/jpeg", "Cache-Control": res.headers.get("Cache-Control") ?? "private, no-store" },
  });
}
