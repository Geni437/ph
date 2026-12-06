// Shared validation for moving a TV or radio schedule entry in the guide.
const TIME_RE = /^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

export interface MoveBody {
  dayOfWeek?: number | null;
  airDate?: string | null;
  startTime?: string;
}

function isRealDate(value: string): boolean {
  if (!DATE_RE.test(value)) return false;
  const parsed = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === value;
}

/** A move gives a start time and/or exactly one of a weekday or a date. */
export function validateMove(body: MoveBody): string | null {
  const weekly = body.dayOfWeek !== undefined && body.dayOfWeek !== null;
  const once = body.airDate !== undefined && body.airDate !== null;
  if (weekly && once) return 'give a dayOfWeek or an airDate, not both';
  if (weekly && !(Number.isInteger(body.dayOfWeek) && body.dayOfWeek! >= 0 && body.dayOfWeek! <= 6)) {
    return 'dayOfWeek must be an integer 0-6 (0 = Sunday)';
  }
  if (once && (typeof body.airDate !== 'string' || !isRealDate(body.airDate))) return 'airDate must be YYYY-MM-DD';
  if (body.startTime !== undefined && (typeof body.startTime !== 'string' || !TIME_RE.test(body.startTime))) {
    return 'startTime must be HH:MM (24-hour)';
  }
  if (!weekly && !once && body.startTime === undefined) return 'nothing to change';
  return null;
}
