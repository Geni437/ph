/** A registration from the welcome page, checked and normalised. */
export interface RegistrationInput {
  kind: 'visitor' | 'partner';
  name: string;
  e164: string;
  birthMonth: number | null;
  birthDay: number | null;
  welcomeOk: boolean;
  inviteOk: boolean;
  partnerType: 'monthly' | 'once' | null;
  pledgeCents: number | null;
  pledgeDay: number | null;
  textsOk: boolean;
}

/**
 * A Namibian number as typed (081 123 4567, 811234567, +264 81…, 264 81…)
 * in E.164, or null when it can't be one.
 */
export function normaliseNumber(raw: string): string | null {
  let s = String(raw ?? '').replace(/[\s\-().]/g, '');
  if (s.startsWith('00')) s = `+${s.slice(2)}`;
  if (s.startsWith('+')) {
    // already international
  } else if (s.startsWith('264')) {
    s = `+${s}`;
  } else if (/^0\d{9}$/.test(s)) {
    s = `+264${s.slice(1)}`;
  } else if (/^8\d{8}$/.test(s)) {
    s = `+264${s}`;
  }
  return /^\+[0-9]{8,15}$/.test(s) ? s : null;
}

const int = (v: unknown): number | null => {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isInteger(n) ? n : NaN;
};

export function parseRegistration(
  body: unknown,
): { ok: true; value: RegistrationInput } | { ok: false; error: string } {
  const b = (body && typeof body === 'object' ? body : {}) as Record<string, unknown>;
  const kind = b.kind === 'partner' ? 'partner' : b.kind === 'visitor' ? 'visitor' : null;
  if (!kind) return { ok: false, error: 'Choose Visitor or Monthly partner.' };
  const name = String(b.name ?? '').trim().replace(/\s+/g, ' ');
  if (name.length < 1 || name.length > 80) return { ok: false, error: 'Please enter your full name.' };
  const e164 = normaliseNumber(String(b.phone ?? ''));
  if (!e164) return { ok: false, error: 'Please enter a valid phone number, like 081 234 5678.' };

  const month = int(b.birthMonth);
  const day = int(b.birthDay);
  if ((month === null) !== (day === null) || Number.isNaN(month) || Number.isNaN(day) ||
    (month !== null && (month < 1 || month > 12)) || (day !== null && (day < 1 || day > 31))) {
    return { ok: false, error: 'Please choose both the day and the month of your birthday, or neither.' };
  }

  let partnerType: 'monthly' | 'once' | null = null;
  let pledgeCents: number | null = null;
  let pledgeDay: number | null = null;
  let textsOk = false;
  if (kind === 'partner') {
    partnerType = b.partnerType === 'once' ? 'once' : 'monthly';
    pledgeCents = int(b.pledgeCents);
    if (Number.isNaN(pledgeCents) || (pledgeCents !== null && (pledgeCents < 0 || pledgeCents > 100_000_000))) {
      return { ok: false, error: 'Please enter a valid amount.' };
    }
    if (partnerType === 'monthly') {
      pledgeDay = int(b.pledgeDay);
      if (Number.isNaN(pledgeDay) || (pledgeDay !== null && (pledgeDay < 1 || pledgeDay > 31))) {
        return { ok: false, error: 'Please choose a reminder date.' };
      }
      textsOk = b.textsOk === true;
    }
  }
  return {
    ok: true,
    value: {
      kind,
      name,
      e164,
      birthMonth: month,
      birthDay: day,
      welcomeOk: kind === 'visitor' && b.welcomeOk === true,
      inviteOk: kind === 'visitor' && b.inviteOk === true,
      partnerType,
      pledgeCents,
      pledgeDay,
      textsOk,
    },
  };
}
