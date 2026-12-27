/** A registration as the texts logic needs it. */
export interface Reg {
  id: string;
  kind: 'visitor' | 'partner';
  name: string;
  e164: string;
  birthMonth: number | null;
  birthDay: number | null;
  welcomeOk: boolean;
  inviteOk: boolean;
  createdAt: Date;
}

export type DueKind = 'welcome_visitor' | 'welcome_partner' | 'invite' | 'birthday';

export interface Due {
  key: string;
  kind: DueKind;
  e164: string;
  name: string;
}

const DAY_MS = 24 * 60 * 60 * 1000;
export const WELCOME_MAX_AGE_MS = 3 * DAY_MS;
export const INVITE_WEEKS = 4;

const timeZone = process.env.REACH_TIMEZONE ?? 'Africa/Windhoek';

/** The church's local calendar date of [at], as YYYY-MM-DD. */
export function localDate(at: Date): string {
  return at.toLocaleDateString('en-CA', { timeZone });
}

const dayNumber = (ymd: string) => Math.round(Date.parse(`${ymd}T00:00:00Z`) / DAY_MS);

function birthdayOn(month: number, day: number, ymd: string): boolean {
  const [y, m, d] = ymd.split('-').map(Number);
  if (month === m && day === d) return true;
  const leap = (y % 4 === 0 && y % 100 !== 0) || y % 400 === 0;
  return !leap && month === 2 && day === 29 && m === 2 && d === 28;
}

/**
 * The automatic texts due on [date] (the church's local YYYY-MM-DD) for
 * registrations from the welcome page. Partners' birthdays are not here:
 * the phone's existing birthday job wishes partners.
 */
export function textsDue(
  regs: Reg[],
  sent: Set<string>,
  optouts: Set<string>,
  date: string,
  now: Date,
): Due[] {
  const out: Due[] = [];
  const add = (d: Due) => {
    if (!sent.has(d.key) && !optouts.has(d.e164)) out.push(d);
  };
  const saturday = new Date(`${date}T12:00:00Z`).getUTCDay() === 6;
  const year = date.slice(0, 4);

  // The newest registration of each number speaks for it.
  const newest = new Map<string, Reg>();
  for (const r of regs) {
    const prev = newest.get(r.e164);
    if (!prev || prev.createdAt < r.createdAt) newest.set(r.e164, r);
  }

  for (const r of [...regs].sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime())) {
    const age = now.getTime() - r.createdAt.getTime();
    if ((r.kind === 'partner' || r.welcomeOk) && age >= 0 && age <= WELCOME_MAX_AGE_MS) {
      // Once per number and kind: someone who scans again next week is
      // not welcomed twice (a visitor who later partners is thanked once).
      const kind = r.kind === 'partner' ? 'welcome_partner' : 'welcome_visitor';
      add({ key: `${kind}:${r.e164}`, kind, e164: r.e164, name: r.name });
    }
    if (newest.get(r.e164) !== r || r.kind !== 'visitor') continue;
    const since = dayNumber(date) - dayNumber(localDate(r.createdAt));
    if (saturday && r.inviteOk && since >= 0 && since <= INVITE_WEEKS * 7) {
      add({ key: `invite:${r.id}:${date}`, kind: 'invite', e164: r.e164, name: r.name });
    }
    if (r.birthMonth && r.birthDay && (r.welcomeOk || r.inviteOk) && birthdayOn(r.birthMonth, r.birthDay, date)) {
      add({ key: `birthday:${r.e164}:${year}`, kind: 'birthday', e164: r.e164, name: r.name });
    }
  }
  return out;
}
