// Returns every member's email/created_at/last_sign_in_at (from
// auth.users, invisible to a normal RLS-scoped client query) joined with
// their profiles row, for the admin app's Users screen. Read-only — role
// changes still go through the normal `profiles` RLS-scoped update
// (`profiles_update_admin`), no privileged write happens here.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

Deno.serve(async (req) => {
  if (req.method !== 'GET') return errorResponse('Method not allowed', 405);

  const user = await getAuthenticatedUser(req);
  if (!user) return errorResponse('Unauthorized', 401);

  const admin = createAdminClient();

  // Verify the caller is an admin before using the service-role key to
  // read auth.users — this function's own authorization check, since
  // service-role bypasses RLS entirely.
  const { data: callerProfile } = await admin
    .from('profiles')
    .select('role')
    .eq('id', user.id)
    .maybeSingle();
  if (callerProfile?.role !== 'admin') return errorResponse('Forbidden', 403);

  // `listUsers` defaults to a single page of 50 — walk every page so a
  // church with more than 50 accounts doesn't silently lose the rest
  // from the admin Users screen with no error or "load more" signal.
  // The 200-page cap (at 1000/page, 200,000 accounts) is only a
  // runaway-loop safety net, not an expected ceiling.
  const perPage = 1000;
  const allAuthUsers: Awaited<
    ReturnType<typeof admin.auth.admin.listUsers>
  >['data']['users'] = [];
  for (let page = 1; page <= 200; page++) {
    const { data, error } = await admin.auth.admin.listUsers({ page, perPage });
    if (error) return errorResponse(error.message, 500);
    allAuthUsers.push(...data.users);
    if (data.users.length < perPage) break;
  }

  const { data: profiles, error: profilesError } = await admin
    .from('profiles')
    .select('id, display_name, avatar_url, role');
  if (profilesError) return errorResponse(profilesError.message, 500);

  const profileById = new Map(profiles.map((p) => [p.id, p]));

  const users = allAuthUsers.map((authUser) => {
    const profile = profileById.get(authUser.id);
    return {
      id: authUser.id,
      email: authUser.email ?? null,
      createdAt: authUser.created_at,
      lastSignInAt: authUser.last_sign_in_at ?? null,
      displayName: profile?.display_name ?? null,
      avatarUrl: profile?.avatar_url ?? null,
      role: profile?.role ?? 'member',
    };
  });

  return jsonResponse({ users });
});
