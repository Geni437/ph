-- Fund cover image, admin-editable -- giving_screen/fund_detail_screen
-- currently show a keyword-guessed icon (fund_icon.dart) standing in
-- for a real image, with no way for an admin to set one.
alter table public.funds add column image_url text;
