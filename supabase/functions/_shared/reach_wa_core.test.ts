// Run: node --test _shared/reach_wa_core.test.ts  (Node 22.6+ strips types)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import {
  canMove,
  cleanBody,
  clientIdOf,
  isConfigured,
  statusUpdates,
  templatePayload,
  verifySignature,
} from './reach_wa_core.ts';

test('templatePayload strips the + and puts the body in the one parameter', () => {
  assert.deepEqual(templatePayload('+264811234567', 'Hello', 'church_message', 'en'), {
    messaging_product: 'whatsapp',
    to: '264811234567',
    type: 'template',
    template: {
      name: 'church_message',
      language: { code: 'en' },
      components: [{ type: 'body', parameters: [{ type: 'text', text: 'Hello' }] }],
    },
  });
});

test('Meta\'s hello_world sample has no fill-in, so no parameters are sent', () => {
  assert.deepEqual(templatePayload('+264811234567', 'Hello', 'hello_world', 'en_US'), {
    messaging_product: 'whatsapp',
    to: '264811234567',
    type: 'template',
    template: { name: 'hello_world', language: { code: 'en_US' } },
  });
});

test('cleanBody flattens line breaks and tabs, keeps emoji', () => {
  assert.equal(cleanBody('Hi\n\nall\t👋'), 'Hi all 👋');
  assert.equal(cleanBody('  a      b  '), 'a b');
});

test('cleanBody caps at 1000 characters', () => {
  assert.equal(cleanBody('x'.repeat(1200)).length, 1000);
});

const env = {
  WA_TOKEN: 't',
  WA_PHONE_NUMBER_ID: '1',
  WA_TEMPLATE_NAME: 'n',
  WA_TEMPLATE_LANG: 'en',
  WA_APP_SECRET: 's',
  WA_VERIFY_TOKEN: 'v',
};

test('isConfigured needs all six secrets', () => {
  assert.equal(isConfigured(env), true);
  for (const k of Object.keys(env)) {
    assert.equal(isConfigured({ ...env, [k]: undefined }), false, k);
    assert.equal(isConfigured({ ...env, [k]: '' }), false, k);
  }
});

test('statusUpdates reads delivered and failed from a Meta webhook', () => {
  const hook = {
    object: 'whatsapp_business_account',
    entry: [
      {
        id: '1',
        changes: [
          {
            field: 'messages',
            value: {
              messaging_product: 'whatsapp',
              statuses: [
                { id: 'wamid.A', status: 'delivered', timestamp: '1', recipient_id: '2648' },
                {
                  id: 'wamid.B',
                  status: 'failed',
                  timestamp: '1',
                  recipient_id: '2648',
                  errors: [{ code: 131026, title: 'Message undeliverable' }],
                },
                { id: 'wamid.C', status: 'deleted' },
              ],
            },
          },
        ],
      },
    ],
  };
  assert.deepEqual(statusUpdates(hook), [
    { wamid: 'wamid.A', state: 'delivered' },
    { wamid: 'wamid.B', state: 'failed', error: 'Message undeliverable' },
  ]);
  assert.deepEqual(statusUpdates({}), []);
  assert.deepEqual(statusUpdates(null), []);
});

test('verifySignature accepts the right HMAC and rejects a tampered body', async () => {
  const body = '{"object":"whatsapp_business_account"}';
  const sig = 'sha256=' + createHmac('sha256', 'secret').update(body).digest('hex');
  assert.equal(await verifySignature(body, sig, 'secret'), true);
  assert.equal(await verifySignature(body + ' ', sig, 'secret'), false);
  assert.equal(await verifySignature(body, null, 'secret'), false);
  assert.equal(await verifySignature(body, 'sha256=00', 'secret'), false);
});

test('canMove never downgrades; failed only replaces sent', () => {
  assert.equal(canMove('sent', 'delivered'), true);
  assert.equal(canMove('delivered', 'read'), true);
  assert.equal(canMove('sent', 'read'), true);
  assert.equal(canMove('read', 'delivered'), false);
  assert.equal(canMove('delivered', 'sent'), false);
  assert.equal(canMove('sent', 'failed'), true);
  assert.equal(canMove('delivered', 'failed'), false);
  assert.equal(canMove('failed', 'delivered'), false);
});

test('clientIdOf takes only a real uuid, so a retry can find its send', () => {
  assert.equal(
    clientIdOf({ clientId: '3F2504E0-4F89-41D3-9A0C-0305E82C3301' }),
    '3f2504e0-4f89-41d3-9a0c-0305e82c3301',
  );
  assert.equal(clientIdOf({ clientId: 'not-a-uuid' }), null);
  assert.equal(clientIdOf({ clientId: 42 }), null);
  assert.equal(clientIdOf({}), null);
  assert.equal(clientIdOf(null), null);
});
