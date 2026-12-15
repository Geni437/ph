-- Every TV video plays in the loop, in list order, unless it is set to a fixed
-- time: then it stays out of the loop and plays only where it is placed on the
-- timeline. Safe to re-run.
alter table media_items add column if not exists tv_fixed boolean not null default false;
