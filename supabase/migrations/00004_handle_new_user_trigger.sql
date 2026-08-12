-- Creates a profiles row automatically whenever a new auth.users row is
-- inserted, instead of relying on a client-side insert after signUp().
-- This is required because Supabase's default email-confirmation flow
-- means the client has no authenticated session immediately after
-- signUp() returns, so a client-side insert would fail the
-- "profiles_insert_own" RLS policy (auth.uid() = id) until the user
-- actually confirms and signs in. Running as a security definer trigger
-- bypasses RLS entirely, which is safe here because it only ever inserts a
-- single row scoped to the exact new auth.users.id.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  chosen_name text;
begin
  chosen_name := nullif(trim(new.raw_user_meta_data ->> 'display_name'), '');

  if chosen_name is null then
    chosen_name := split_part(new.email, '@', 1);
  end if;

  insert into public.profiles (id, display_name)
  values (new.id, chosen_name);

  return new;
end;
$$;

create trigger trg_handle_new_user
  after insert on auth.users
  for each row
  execute function public.handle_new_user();
