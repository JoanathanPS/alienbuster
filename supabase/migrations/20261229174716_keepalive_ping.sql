-- Keepalive: one tiny write, callable with the public key, and nothing else.
create schema if not exists keepalive;
revoke all on schema keepalive from public, anon, authenticated;

create table if not exists keepalive.beat (
  id boolean primary key default true check (id),
  beat_at timestamptz not null default now()
);
alter table keepalive.beat enable row level security;
revoke all on table keepalive.beat from public, anon, authenticated;
insert into keepalive.beat (id) values (true) on conflict do nothing;

-- Returns when the last write happened, then writes again (at most once every 5 minutes).
create or replace function public.keepalive_ping()
returns json
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  prev timestamptz;
begin
  select beat_at into prev from keepalive.beat where id;
  update keepalive.beat set beat_at = now()
   where id and beat_at < now() - interval '5 minutes';
  return json_build_object('previous', prev, 'now', now());
end;
$$;

revoke all on function public.keepalive_ping() from public, anon, authenticated;
grant execute on function public.keepalive_ping() to anon;

-- Make the Data API see the new function straight away.
notify pgrst, 'reload schema';
