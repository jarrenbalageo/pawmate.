"use client";

import { Suspense, useActionState, useState } from "react";
import { useSearchParams } from "next/navigation";
import { login } from "@/app/actions";
import { BrandLockup } from "@/components/brand";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Field, FieldGroup, FieldLabel } from "@/components/ui/field";
import { Input } from "@/components/ui/input";
import { Spinner } from "@/components/ui/spinner";

export default function LoginPage() {
  const [error, action, pending] = useActionState(login, null);
  const [email, setEmail] = useState("");
  return (
    <main className="flex flex-1 items-center justify-center p-4">
      <Card className="w-full max-w-sm">
        <CardHeader className="gap-4">
          <BrandLockup subtitle="Staff" />
          <CardTitle><h1>Sign in</h1></CardTitle>
        </CardHeader>
        <CardContent>
          <form action={action}>
            <Suspense><ReturnTo /></Suspense>
            <FieldGroup>
              {error && <Alert variant="destructive"><AlertDescription>{error}</AlertDescription></Alert>}
              <Field>
                <FieldLabel htmlFor="email">Email</FieldLabel>
                <Input id="email" name="email" type="email" autoComplete="username" required value={email} onChange={(e) => setEmail(e.target.value)} />
              </Field>
              <Field>
                <FieldLabel htmlFor="password">Password</FieldLabel>
                <Input id="password" name="password" type="password" autoComplete="current-password" required />
              </Field>
              <Button type="submit" disabled={pending}>{pending && <Spinner data-icon="inline-start" />}Log in</Button>
            </FieldGroup>
          </form>
        </CardContent>
      </Card>
    </main>
  );
}

function ReturnTo() {
  const report = useSearchParams().get("report");
  return report && <input type="hidden" name="report" value={report} />;
}
