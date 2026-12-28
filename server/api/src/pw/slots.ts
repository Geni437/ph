// Awaken Prayer Watch: slot lookups through Supabase REST with the member's
// own token (RLS decides what they may see). Test mode reads PW_TEST_FIXTURE.
// Only successful answers are cached; a failed lookup throws LookupError.
import { readFileSync } from 'node:fs';
import { config } from '../config.js';

export type PwSlot = {
  id: string;
  watchId: string;
  startsAt: Date;
  endsAt: Date;
  memberId: string | null;
  memberName: string | null;
};

type RawSlot = { id: string; watchId: string; startsAt: string; endsAt: string; memberId: string | null; memberName: string | null };
const toSlot = (r: RawSlot): PwSlot => ({ ...r, startsAt: new Date(r.startsAt), endsAt: new Date(r.endsAt) });

/** Supabase could not answer (network, timeout, 5xx): not the same as "no such row". */
export class LookupError extends Error {}

type Fixture = { slots?: RawSlot[]; names?: Record<string, string>; classes?: Array<Record<string, unknown>>; fail?: boolean };
export function fixtureFile(): Fixture | null {
  if (!config.pwTestJwtSecret || !process.env.PW_TEST_FIXTURE) return null;
  const fx = JSON.parse(readFileSync(process.env.PW_TEST_FIXTURE, 'utf8')) as Fixture;
  if (fx.fail) throw new LookupError('test fixture failure');
  return fx;
}
function fixture(): PwSlot[] | null {
  const fx = fixtureFile();
  return fx ? (fx.slots ?? []).map(toSlot) : null;
}

const cache = new Map<string, { at: number; value: unknown }>();
async function cached<T>(key: string, load: () => Promise<T>): Promise<T> {
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < 60_000) return hit.value as T;
  const value = await load(); // a throw is not cached
  if (cache.size > 2000) cache.clear();
  cache.set(key, { at: Date.now(), value });
  return value;
}

export async function rest(path: string, token: string): Promise<unknown[]> {
  if (!config.supabaseUrl || !config.supabaseAnonKey) return [];
  let res: Response;
  try {
    res = await fetch(`${config.supabaseUrl}/rest/v1/${path}`, {
      headers: { apikey: config.supabaseAnonKey, authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(5000),
    });
  } catch (e) {
    throw new LookupError(String(e));
  }
  if (res.status === 401 || res.status === 403) return []; // RLS: not theirs to see
  if (!res.ok) throw new LookupError(`supabase ${res.status}`);
  return (await res.json()) as unknown[];
}

type Row = { id: string; watch_id: string; starts_at: string; ends_at: string; member_id: string | null; member_name: string | null };
const fromRow = (r: Row): PwSlot => ({
  id: r.id,
  watchId: r.watch_id,
  startsAt: new Date(r.starts_at),
  endsAt: new Date(r.ends_at),
  memberId: r.member_id,
  memberName: r.member_name ?? null,
});
const SELECT = 'select=id,watch_id,starts_at,ends_at,member_id,member_name';
const UUID = /^[0-9a-f-]{36}$/i;

export async function getSlot(slotId: string, token: string): Promise<PwSlot | null> {
  if (!UUID.test(slotId)) return null;
  const fx = fixture();
  if (fx) return fx.find((s) => s.id === slotId) ?? null;
  return cached(`slot:${slotId}`, async () => {
    const rows = (await rest(`pw_slots?id=eq.${slotId}&${SELECT}`, token)) as Row[];
    return rows[0] ? fromRow(rows[0]) : null;
  });
}

export async function getWatchSlots(watchId: string, token: string): Promise<PwSlot[]> {
  if (!UUID.test(watchId)) return [];
  const fx = fixture();
  if (fx) return fx.filter((s) => s.watchId === watchId).sort((a, b) => +a.startsAt - +b.startsAt);
  return cached(`watch:${watchId}`, async () =>
    ((await rest(`pw_slots?watch_id=eq.${watchId}&${SELECT}&order=starts_at`, token)) as Row[]).map(fromRow));
}

/** The signed-in member's own display name (their own profile row), cached. */
export async function getDisplayName(userId: string, token: string): Promise<string | null> {
  if (!UUID.test(userId)) return null;
  const fx = fixtureFile();
  if (fx) return fx.names?.[userId] ?? null;
  return cached(`name:${userId}`, async () => {
    const rows = (await rest(`profiles?id=eq.${userId}&select=display_name`, token)) as Array<{ display_name?: string }>;
    return rows[0]?.display_name ?? null;
  });
}
