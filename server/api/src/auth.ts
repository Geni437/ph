import type { FastifyReply, FastifyRequest } from 'fastify';
import { config } from './config.js';

/** Returns true (and sends a 401) if the request should be rejected — call
 * sites do `if (rejectUnlessAuthorized(request, reply)) return;`. Unset
 * `API_AUTH_TOKEN` means no auth at all, matching this project's existing
 * "optional, off by default for local dev" pattern for secrets. */
export function rejectUnlessAuthorized(request: FastifyRequest, reply: FastifyReply): boolean {
  if (!config.apiAuthToken) return false;
  const header = request.headers.authorization;
  if (header === `Bearer ${config.apiAuthToken}`) return false;
  reply.code(401).send({ error: 'Unauthorized' });
  return true;
}
