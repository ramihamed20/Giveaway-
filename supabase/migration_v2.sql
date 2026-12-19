-- Migration v2: run this in your existing Supabase SQL Editor
-- 1) Update 25% discount prize from 1 winner to 2 winners (total 7 winners)
-- 2) Enforce unique Lock-in account name per entry (case-insensitive)

update public.contest_prizes
set winner_limit = 2
where id = 4;

create unique index if not exists contest_entries_account_unique_idx
  on public.contest_entries (lower(btrim(display_name)));

create or replace function public.contest_register(
  p_name text,
  p_code text,
  p_receipt_digest text,
  p_ip_digest text
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_open boolean;
  v_count integer;
  v_id uuid;
begin
  select registration_open into v_open
  from public.contest_settings where id = true for update;
  if not found or not v_open then
    raise exception 'REGISTRATION_CLOSED';
  end if;
  if exists (
    select 1 from public.contest_entries
    where lower(btrim(display_name)) = lower(btrim(p_name))
  ) then
    raise exception 'ACCOUNT_ALREADY_REGISTERED';
  end if;
  if p_ip_digest is not null then
    select count(*) into v_count from public.contest_entries
    where ip_digest = p_ip_digest;
    if v_count >= 5 then
      raise exception 'IP_RATE_LIMIT';
    end if;
    if exists (select 1 from public.contest_entries where ip_digest = p_ip_digest and created_at > now() - interval '20 seconds') then
      raise exception 'IP_WAIT';
    end if;
  end if;
  insert into public.contest_entries(display_name, chosen_code, receipt_digest, ip_digest)
  values (btrim(p_name), p_code, p_receipt_digest, p_ip_digest)
  returning id into v_id;
  return v_id;
end;
$$;
revoke all on function public.contest_register(text,text,text,text) from public, anon, authenticated;
grant execute on function public.contest_register(text,text,text,text) to service_role;
