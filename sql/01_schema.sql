-- Riverdale Learning Hub: schema, security rules, realtime
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.hub_profiles(
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','teacher','student','parent')),
  student_id text,
  display_name text not null default ''
);
create table if not exists public.hub_docs(
  coll text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid(),
  primary key (coll,id)
);
alter table public.hub_profiles enable row level security;
alter table public.hub_docs enable row level security;

create or replace function public.hub_role() returns text language sql stable security definer set search_path=public as
$$ select role from public.hub_profiles where user_id = auth.uid() $$;
create or replace function public.hub_sid() returns text language sql stable security definer set search_path=public as
$$ select student_id from public.hub_profiles where user_id = auth.uid() $$;
create or replace function public.hub_can_write(c text, d jsonb) returns boolean language sql stable security definer set search_path=public as
$$ select case public.hub_role()
     when 'admin' then true
     when 'teacher' then true
     when 'student' then c in ('subs','portfolio','service') and d->>'studentId' = public.hub_sid()
     when 'parent' then c = 'excusals' and d->>'studentId' = public.hub_sid()
     else false end $$;

drop policy if exists p_prof_read on public.hub_profiles;
create policy p_prof_read on public.hub_profiles for select to authenticated using (user_id = auth.uid() or public.hub_role() = 'admin');

drop policy if exists p_docs_read on public.hub_docs;
drop policy if exists p_docs_ins on public.hub_docs;
drop policy if exists p_docs_upd on public.hub_docs;
drop policy if exists p_docs_del on public.hub_docs;
create policy p_docs_read on public.hub_docs for select to authenticated using (public.hub_role() is not null);
create policy p_docs_ins on public.hub_docs for insert to authenticated with check (public.hub_can_write(coll, data));
create policy p_docs_upd on public.hub_docs for update to authenticated using (public.hub_can_write(coll, data)) with check (public.hub_can_write(coll, data));
create policy p_docs_del on public.hub_docs for delete to authenticated using (public.hub_role() in ('admin','teacher') or public.hub_can_write(coll, data));

-- students and parents cannot set their own marks, teacher feedback, approvals or decisions
create or replace function public.hub_guard() returns trigger language plpgsql security definer set search_path=public as $$
declare r text := public.hub_role();
begin
  new.updated_at := now(); new.updated_by := auth.uid();
  if r in ('student','parent') then
    if new.coll = 'subs' then
      new.data := new.data - 'scores' - 'comment' || jsonb_build_object('scores', coalesce(old.data->'scores','null'::jsonb), 'comment', coalesce(old.data->'comment','""'::jsonb));
    elsif new.coll = 'portfolio' then
      new.data := new.data || jsonb_build_object('teacherComment', coalesce(old.data->'teacherComment','""'::jsonb));
    elsif new.coll = 'service' then
      new.data := new.data || jsonb_build_object('status', coalesce(old.data->'status','"Proposed"'::jsonb), 'teacherComment', coalesce(old.data->'teacherComment','""'::jsonb));
    elsif new.coll = 'excusals' then
      new.data := new.data || jsonb_build_object('status', coalesce(old.data->'status','"Pending"'::jsonb), 'reply', coalesce(old.data->'reply','""'::jsonb));
    end if;
  end if;
  return new;
end $$;
drop trigger if exists hub_guard_t on public.hub_docs;
create trigger hub_guard_t before insert or update on public.hub_docs for each row execute function public.hub_guard();

revoke all on function public.hub_guard() from public, anon, authenticated;
grant select, insert, update, delete on public.hub_docs to authenticated;
grant select on public.hub_profiles to authenticated;

do $$ begin alter publication supabase_realtime add table public.hub_docs; exception when duplicate_object then null; end $$;
