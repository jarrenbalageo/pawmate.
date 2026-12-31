import { ListView, loadList, PhotoGrid } from "@/components/views";
import type { Photo, Search } from "@/lib/types";

export default async function PhotosPage({ searchParams }: { searchParams: Search }) {
  const list = await loadList<Photo>("/photos", searchParams, "moderate", ["pending", "approved", "rejected"], "pending");
  return <ListView title="Photos" list={list}><PhotoGrid photos={list.page.data} /></ListView>;
}
