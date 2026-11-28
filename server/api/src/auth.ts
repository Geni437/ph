import { timingSafeEqual } from 'node:crypto';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { config } from './config.js';

function tokenMatches(header: string | undefined, token: string): boolean {
  if (!header) return false;
  const given = Buffer.from(header);
  const expected = Buffer.from(`Bearer ${token}`);
  return given.length === expected.length && timingSafeEqual(given, expected);
}

export function rejectUnlessAuthorized(request: FastifyRequest, reply: FastifyReply): boolean {
  if (!config.apiAuthToken) return false;
  // Browsers send CORS preflights without credentials; they carry no body
  // and change nothing, so letting them through keeps a future web uploader possible.
  if (request.method === 'OPTIONS') return false;
  if (tokenMatches(request.headers.authorization, config.apiAuthToken)) return false;
  reply.code(401).send({ error: 'Unauthorized' });
  return true;
}
