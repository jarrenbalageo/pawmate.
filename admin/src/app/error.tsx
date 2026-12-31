"use client";

import { Button } from "@/components/ui/button";
import { Empty, EmptyContent, EmptyDescription, EmptyHeader, EmptyTitle } from "@/components/ui/empty";

export default function ErrorPage({ retry }: { error: Error; retry: () => void }) {
  return (
    <Empty>
      <EmptyHeader>
        <EmptyTitle>Couldn’t load this page</EmptyTitle>
        <EmptyDescription>Check that the Pawmate API is running, then try again.</EmptyDescription>
      </EmptyHeader>
      <EmptyContent><Button onClick={() => retry()}>Try again</Button></EmptyContent>
    </Empty>
  );
}
