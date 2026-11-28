import { timingSafeEqual } from 'node:crypto';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { config } from './config.js';

function tokenMatches(header: string | undefined, token: string): boolean {
  // The auth scheme is case-insensitive (RFC 7235); the token itself is not.
  const match = header ? /^bearer (.+)$/i.exec(header) : null;
  if (!match) return false;
  const given = Buffer.from(match[1]);
  const expected = Buffer.from(token);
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
