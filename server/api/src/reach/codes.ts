import { randomInt } from 'node:crypto';
import type { Pool } from 'pg';

// Check-in codes: six characters people can read out loud (no I, L, O, 0, 1).
const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

export function newCode(): string {
  let s = '';
  for (let i = 0; i < 6; i++) s += ALPHABET[randomInt(ALPHABET.length)];
  return s;
}

/** The code in a scanned QR ("AWAKEN:ABC234") or typed text, or null. */
export function codeFrom(text: string): string | null {
  const s = String(text ?? '').trim().toUpperCase().replace(/^AWAKEN:/, '');
  return /^[A-HJ-NP-Z2-9]{6}$/.test(s) ? s : null;
}

/** The number's code, made on first use (stable after that). */
export async function codeFor(pool: Pool, e164: string, name: string): Promise<string> {
  for (let attempt = 0; attempt < 5; attempt++) {
    const { rows } = await pool.query<{ code: string }>(
      `insert into reach_codes (e164, code, name) values ($1, $2, $3)
       on conflict (e164) do update set name = case when excluded.name <> '' then excluded.name else reach_codes.name end
       returning code`,
      [e164, newCode(), name.slice(0, 80)],
    ).catch((err: { code?: string }) => {
      if (err.code === '23505') return { rows: [] as { code: string }[] }; // code taken: try another
      throw err;
    });
    if (rows[0]) return rows[0].code;
  }
  throw new Error('Could not make a check-in code');
}

/** "Visitor 547" for someone we only know by number. */
export const visitorName = (e164: string) => `Visitor ${e164.slice(-3)}`;
