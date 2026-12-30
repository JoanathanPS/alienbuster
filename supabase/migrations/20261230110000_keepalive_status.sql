-- Read-only: when the last keepalive write happened. The supalive Chrome extension uses it.
create or replace function public.keepalive_status()
returns json
language sql
stable
security definer
set search_path = ''
as $$
  select json_build_object('last', (select beat_at from keepalive.beat where id), 'now', now());
$$;

revoke all on function public.keepalive_status() from public, anon, authenticated;
grant execute on function public.keepalive_status() to anon;

-- Make the Data API see the new function straight away.
notify pgrst, 'reload schema';
