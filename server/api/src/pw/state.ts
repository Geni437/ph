// Awaken Prayer Watch: what is live right now, per watch. The live engine
// (live.ts) writes it; the routes read it.
import { config } from '../config.js';

export type LiveSnapshot = {
  live: boolean;
  slotId: string | null;
  memberName: string | null;
  startedAt: string | null;
  listeners: number;
  amens: number;
  pointIndex: number;
};

export const liveByWatch = new Map<string, LiveSnapshot>();

export const idle = (): LiveSnapshot => ({ live: false, slotId: null, memberName: null, startedAt: null, listeners: 0, amens: 0, pointIndex: 0 });

export function hlsUrlFor(watchId: string): string | null {
  return config.liveHlsBase ? `${config.liveHlsBase.replace(/\/$/, '')}/hls/live/pw-${watchId}/index.m3u8` : null;
}
