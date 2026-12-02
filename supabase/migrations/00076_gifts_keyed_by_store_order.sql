-- Each Google Play charge is one gift. A subscription keeps the same
-- purchase token for its whole life, so its renewals (recorded from Google
-- Play's real-time notifications, google-play-notifications function) can't
-- be told apart by token: every charge has its own Google order id instead
-- (GPA.1234-...; renewals add ..0, ..1, ...). Gifts are now unique per
-- order, and the token is only an index for finding a subscription's gifts.
alter table public.gifts add column store_order_id text;
update public.gifts set store_order_id = store_purchase_token where store_order_id is null;
alter table public.gifts add constraint gifts_store_order_id_key unique (store_order_id);

alter table public.gifts drop constraint gifts_store_purchase_token_key;
create index gifts_store_purchase_token_idx on public.gifts (store_purchase_token);
