import type { Pool } from 'pg';

// Background upkeep for Awaken Connect, every minute: texts the church phone
// took but never reported on become "unconfirmed" (never sent again: the
// phone may have sent them), and scheduled texts that are due are queued.

export const STALE_SENDING_MINUTES = 10;

type Step = (pool: Pool, now: Date) => Promise<void>;
const steps: Step[] = [];

/** Adds a step run on every sweep (used by scheduled texts and backups). */
export function addSweepStep(step: Step) {
  steps.push(step);
}

export async function markStaleSending(pool: Pool) {
  await pool.query(
    `update reach_outbox set state = 'unconfirmed', error = 'No result from the church phone',
            updated_at = now()
      where state = 'sending' and claimed_at < now() - make_interval(mins => $1)`,
    [STALE_SENDING_MINUTES],
  );
}

export async function runReachSweep(pool: Pool, now = new Date()) {
  await markStaleSending(pool);
  for (const step of steps) await step(pool, now);
}

export function startReachSweeps(pool: Pool, log: { error: (o: unknown, m?: string) => void }) {
  let running = false;
  const tick = async () => {
    if (running) return;
    running = true;
    try {
      await runReachSweep(pool);
    } catch (err) {
      log.error({ err }, 'reach sweep failed');
    } finally {
      running = false;
    }
  };
  const timer = setInterval(tick, 60_000);
  timer.unref();
  void tick();
}
