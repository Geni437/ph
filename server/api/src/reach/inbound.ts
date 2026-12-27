/** The same rule as the Reach app's ChurchTexts.isStop (Java \p{Punct} = ASCII punctuation). */
export function isStopText(body: string): boolean {
  const clean = String(body ?? '').trim().replace(/[!-/:-@[-`{-~]/g, '').trim().toUpperCase();
  return clean === 'STOP' || clean.startsWith('STOP ');
}

export interface TextRegistration {
  kind: 'visitor' | 'partner';
  name: string;
  pledgeCents: number | null;
  pledgeDay: number | null;
  yes: boolean;
}

/**
 * A registration sent by text to the church number:
 * `VISITOR | name | YES` or `PARTNER | name | N$300 | 25 | YES`
 * (any case, YES optional = consent to texts). Null when it isn't one.
 */
export function parseTextRegistration(body: string): TextRegistration | null {
  const parts = String(body ?? '').split('|').map((p) => p.trim().replace(/\s+/g, ' '));
  const head = parts[0]?.toUpperCase();
  if (head !== 'VISITOR' && head !== 'PARTNER') return null;
  const name = parts[1] ?? '';
  if (name.length < 1 || name.length > 80) return null;
  const yes = (s: string | undefined) => (s ?? '').toUpperCase() === 'YES';
  if (head === 'VISITOR') {
    if (parts.length > 3) return null;
    return { kind: 'visitor', name, pledgeCents: null, pledgeDay: null, yes: yes(parts[2]) };
  }
  if (parts.length < 4 || parts.length > 5) return null;
  const amount = /^(?:N\$|NAD)?\s*(\d{1,7}(?:[.,]\d{1,2})?)$/i.exec(parts[2]);
  const day = /^\d{1,2}$/.test(parts[3]) ? Number(parts[3]) : NaN;
  if (!amount || !(day >= 1 && day <= 31)) return null;
  const cents = Math.round(Number(amount[1].replace(',', '.')) * 100);
  if (cents <= 0) return null;
  return { kind: 'partner', name, pledgeCents: cents, pledgeDay: day, yes: yes(parts[4]) };
}
