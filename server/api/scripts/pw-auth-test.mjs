// Prayer Watch: the server accepts Supabase sessions. Run via scripts/pw-test-run.sh.
import { check, done, get, token } from './pw-test-lib.mjs';

const member = '11111111-1111-1111-1111-111111111111';
let r = await get('/api/pw/me/stats', token(member));
check(r.status === 200, 'valid token gets stats', String(r.status));
check(r.body?.hoursPrayed === 0 && r.body?.watchesKept === 0, 'empty stats are zero', JSON.stringify(r.body));
r = await get('/api/pw/me/stats', token(member, { expIn: -10 }));
check(r.status === 401, 'expired token refused', String(r.status));
r = await get('/api/pw/me/stats', 'not.a.token');
check(r.status === 401, 'garbage token refused', String(r.status));
r = await get('/api/pw/me/stats');
check(r.status === 401, 'missing token refused', String(r.status));
done();
