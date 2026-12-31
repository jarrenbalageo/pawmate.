export const label = (value: string) => {
  const text = value.replace(/[_.]/g, " ");
  return text.charAt(0).toUpperCase() + text.slice(1);
};

// Fixed zone so server and client render the same text.
const zone = process.env.NEXT_PUBLIC_TIME_ZONE ?? "Asia/Manila";

export const date = (value: string | null) =>
  value ? new Date(value).toLocaleDateString("en-PH", { dateStyle: "medium", timeZone: zone }) : "—";

export const dateTime = (value: string | null) =>
  value ? new Date(value).toLocaleString("en-PH", { dateStyle: "medium", timeStyle: "short", timeZone: zone }) : "—";

export const UUID = /^[0-9a-f-]{36}$/;

/** Only a report id survives login, which rules out redirects elsewhere. */
export const reportLink = (id: unknown) => (typeof id === "string" && UUID.test(id) ? `/reports?status=all&id=${id}` : "/");
