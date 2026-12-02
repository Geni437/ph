// Renders every .svg under <dir> to a .png beside it, <size> px square.
// Needs @resvg/resvg-js (npm i @resvg/resvg-js) on NODE_PATH or nearby.
// Usage: node render.mjs <dir> <size>
import { readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { createRequire } from 'node:module';

const require = createRequire(join(process.cwd(), 'noop.js'));
const { Resvg } = require('@resvg/resvg-js');

const [dir, size = '192'] = process.argv.slice(2);
const walk = (d) =>
  readdirSync(d).flatMap((f) => (statSync(join(d, f)).isDirectory() ? walk(join(d, f)) : [join(d, f)]));

for (const file of walk(dir).filter((f) => f.endsWith('.svg'))) {
  const png = new Resvg(readFileSync(file), { fitTo: { mode: 'width', value: Number(size) } }).render().asPng();
  writeFileSync(file.replace(/\.svg$/, '.png'), png);
  console.log('rendered', file);
}
