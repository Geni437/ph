// Runs a .sql file against the live Supabase project through the Management
// API (no database password needed).
//   node tool/supabase_sql.mjs --rollback <file>   test: everything is undone
//   node tool/supabase_sql.mjs --migrate <version> <name> <file>
//                                                  applies a migration and
//                                                  records it in the history
// Needs SUPABASE_ACCESS_TOKEN (a token for the Lincoln project's account);
// SUPABASE_PROJECT_REF defaults to the Lincoln project.
import { readFileSync } from 'node:fs';

const token = process.env.SUPABASE_ACCESS_TOKEN;
const ref = process.env.SUPABASE_PROJECT_REF ?? 'thauugdxgbolwjzhlkkt';
const [mode, ...rest] = process.argv.slice(2);
if (!token || !['--rollback', '--migrate'].includes(mode)) {
  console.error('usage: SUPABASE_ACCESS_TOKEN=… node tool/supabase_sql.mjs --rollback <file> | --migrate <version> <name> <file>');
  process.exit(2);
}

let query;
if (mode === '--rollback') {
  query = `begin;\n${readFileSync(rest[0], 'utf8')}\n;rollback;`;
} else {
  const [version, name, file] = rest;
  if (!/^\d+$/.test(version) || !/^[a-z0-9_]+$/.test(name ?? '')) {
    console.error('version must be digits and name snake_case');
    process.exit(2);
  }
  query = `begin;\n${readFileSync(file, 'utf8')}\n;insert into supabase_migrations.schema_migrations (version, name) values ('${version}', '${name}');\ncommit;`;
}

const res = await fetch(`https://api.supabase.com/v1/projects/${ref}/database/query`, {
  method: 'POST',
  headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
  body: JSON.stringify({ query }),
});
const text = await res.text();
let body;
try {
  body = JSON.parse(text);
} catch {
  body = text;
}
if (!res.ok) {
  console.error(`FAIL (${res.status}): ${body?.message ?? text}`);
  process.exitCode = 1;
} else {
  console.log(Array.isArray(body) ? body.map((r) => Object.values(r).join(' | ')).join('\n') || 'ok' : text);
}
