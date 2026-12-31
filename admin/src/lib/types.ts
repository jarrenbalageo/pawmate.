export type Permission = "moderate" | "verify" | "audit";
export type Staff = { id: string; email: string; role: string; permissions: Permission[] };

export type Page<T> = { data: T[]; meta: { page: number; last_page: number; total: number } };
export type Search = Promise<Record<string, string | string[] | undefined>>;

export type History = { id: string; action: string; reason: string; moderator: string | null; created_at: string };
type Moderated = { history: History[]; actions: string[]; related: Report[] };

export type Report = {
  id: string; subject_type: string; reason: string; priority: string; status: string;
  owner_name: string | null; pet_name: string | null; created_at: string;
};
export type ReportDetail = Report & Moderated & {
  details: string | null; reporter: string | null;
  evidence: { pet_bio?: string; message?: string; sent_at?: string };
  account: Account | null; pet: Pet | null;
};

export type Account = { id: string; email: string; name: string | null; role: string; status: string; created_at: string };
export type AccountDetail = Account & Moderated & { city: string | null; pets: Pet[] };

export type Pet = { id: string; name: string; city: string | null; status: string; created_at: string; owner?: string };
export type PetDetail = Pet & Moderated & {
  account: Account; species: string | null; breed: string | null; sex: string | null;
  bio: string | null; modes: string[]; photos: Photo[];
};

export type Photo = { id: string; status: string; url: string; created_at: string; actions: string[]; pet?: Pet; owner?: string };

export type Verification = { id: string; record: string; pet_name: string; owner: string | null; status: string; created_at: string };
export type VerificationDetail = Verification & {
  record_type: string; recorded_on: string | null; issuer: string | null; notes: string | null;
  scope: string | null; reason: string | null; reviewer: string | null;
  decided_at: string | null; expires_at: string | null; current: boolean;
  documents: { id: string; url: string }[]; actions: string[];
};

export type AuditLog = {
  id: number; actor: string; action: string; subject_type: string | null; subject_id: string | null;
  reason: string | null; metadata: Record<string, unknown>; created_at: string;
};

export type Overview = Partial<Record<"urgent_reports" | "open_reports" | "pending_photos" | "pending_verifications", number>>;
