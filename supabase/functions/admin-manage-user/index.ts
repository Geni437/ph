// Admin user management for the desktop admin's Users page: edit a person's
// details, set a new password, suspend or reactivate them, or delete them.
// These need the service-role key (auth.users), so they live here; the
// caller must be signed in and have profiles.role = 'admin', checked below.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

type Action = 'update' | 'set_password' | 'suspend' | 'reactivate' | 'delete';

interface RequestBody {
  action: Action;
  userId: string;
  displayName?: string;
  email?: string;
  phone?: string | null;
  password?: string;
}

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
// Suspended until the admin reactivates: about 100 years.
const SUSPEND_FOR = '876000h';

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const caller = await getAuthenticatedUser(req);
  if (!caller) return errorResponse('Unauthorized', 401);

  const admin = createAdminClient();
  const { data: callerProfile } = await admin.from('profiles').select('role').eq('id', caller.id).maybeSingle();
  if (callerProfile?.role !== 'admin') return errorResponse('Only admins can manage users', 403);

  let body: RequestBody;
  try {
    body = await req.json();
  } catch {
    return errorResponse('Invalid JSON body');
  }
  const { action, userId } = body;
  if (!userId || !UUID_RE.test(userId)) return errorResponse('userId is required');
  if (userId === caller.id && (action === 'suspend' || action === 'delete')) {
    return errorResponse("You can't suspend or delete your own account", 400);
  }

  switch (action) {
    case 'update': {
      const displayName = body.displayName?.trim();
      const email = body.email?.trim().toLowerCase();
      const phone = body.phone === undefined ? undefined : (body.phone?.trim() || null);
      if (displayName !== undefined && (displayName.length < 1 || displayName.length > 80)) {
        return errorResponse('Name must be 1-80 characters');
      }
      if (email !== undefined && !EMAIL_RE.test(email)) return errorResponse('That email address is not valid');
      if (phone && (phone.length < 3 || phone.length > 32)) return errorResponse('Phone must be 3-32 characters');

      if (email !== undefined) {
        // Confirmed straight away: the admin is vouching for the address.
        const { error } = await admin.auth.admin.updateUserById(userId, { email, email_confirm: true });
        if (error) return errorResponse(error.message, error.status === 422 ? 409 : 400);
      }
      const changes: Record<string, unknown> = {};
      if (displayName !== undefined) changes.display_name = displayName;
      if (phone !== undefined) changes.phone = phone;
      if (Object.keys(changes).length > 0) {
        changes.updated_at = new Date().toISOString();
        const { error } = await admin.from('profiles').update(changes).eq('id', userId);
        if (error) return errorResponse(`Failed to save: ${error.message}`, 500);
      }
      return jsonResponse({ success: true });
    }

    case 'set_password': {
      const password = body.password ?? '';
      if (password.length < 8) return errorResponse('The password must be at least 8 characters');
      // Changing the password also ends the person's existing sign-ins.
      const { error } = await admin.auth.admin.updateUserById(userId, { password });
      if (error) return errorResponse(error.message, 400);
      return jsonResponse({ success: true });
    }

    case 'suspend':
    case 'reactivate': {
      const { error } = await admin.auth.admin.updateUserById(userId, {
        ban_duration: action === 'suspend' ? SUSPEND_FOR : 'none',
      });
      if (error) return errorResponse(error.message, 400);
      return jsonResponse({ success: true });
    }

    case 'delete': {
      // The profile and personal data go with the account; giving records stay,
      // unlinked (migration 00077).
      const { error } = await admin.auth.admin.deleteUser(userId);
      if (error) return errorResponse(error.message, error.status === 404 ? 404 : 400);
      return jsonResponse({ success: true });
    }

    default:
      return errorResponse('Unknown action');
  }
});
