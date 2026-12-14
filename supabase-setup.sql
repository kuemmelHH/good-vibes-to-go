-- Good Vibes to Go – Supabase-Setup
-- Einmal komplett im Supabase SQL Editor ausführen (Run).
-- Das Skript lässt sich jederzeit erneut ausführen (Updates): vorhandene Briefkästen und Briefe bleiben.
-- Sicherheitsprinzip: Die Tabellen sind für den Browser komplett gesperrt (RLS ohne Policies).
-- Die App spricht nur über die Funktionen unten mit der Datenbank. Diese prüfen:
--   * Briefe gibt es nur für die Empfänger:in (mit ihrem persönlichen Schlüssel)
--   * und erst, wenn die Moderation "Alle Briefe öffnen" gedrückt hat.
--   * Die Absenderin wird gespeichert, ist aber erst nach dem Öffnen und nur für die Empfängerin sichtbar.
--   * Briefe haben keinen Zeitstempel.

create extension if not exists pgcrypto;

create table if not exists rooms (
  code       text primary key,
  admin_key  text not null default encode(gen_random_bytes(12), 'hex'),
  is_open    boolean not null default false,
  is_closed  boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists people (
  id    uuid primary key default gen_random_uuid(),
  room  text not null references rooms(code) on delete cascade,
  name  text not null check (char_length(name) between 1 and 30),
  pkey  text not null default encode(gen_random_bytes(12), 'hex')
);

create table if not exists posts (
  id        uuid primary key default gen_random_uuid(),
  room      text not null references rooms(code) on delete cascade,
  to_person uuid not null references people(id) on delete cascade,
  from_person uuid references people(id) on delete set null,
  a1        text not null check (char_length(a1) between 1 and 280),
  a2        text not null default '' check (char_length(a2) <= 280),
  sticker   text not null default 'heart' check (char_length(sticker) <= 20),
  k         double precision not null default random()
);

-- Update für Datenbanken von vor dem 14.12.2026 (Karte 11):
alter table posts add column if not exists from_person uuid references people(id) on delete set null;

alter table rooms  enable row level security;
alter table people enable row level security;
alter table posts  enable row level security;
revoke all on rooms, people, posts from anon, authenticated;

-- Hilfsfunktion: gehört diese Person mit diesem Schlüssel zu diesem Raum?
create or replace function gv_me_ok(p_room text, p_person uuid, p_pkey text)
returns boolean language sql security definer set search_path = public stable as $$
  select exists(select 1 from people where id = p_person and room = p_room and pkey = p_pkey);
$$;

create or replace function gv_create_room(p_code text)
returns table(code text, admin_key text)
language plpgsql security definer set search_path = public as $$
declare c text := upper(trim(p_code));
begin
  if c !~ '^[A-Z0-9-]{4,24}$' then raise exception 'Der Code darf nur Buchstaben, Zahlen und Bindestriche haben (4–24 Zeichen).'; end if;
  if exists(select 1 from rooms r where r.code = c) then raise exception 'Diesen Code gibt es schon. Bitte einen anderen wählen.'; end if;
  return query insert into rooms(code) values (c) returning rooms.code, rooms.admin_key;
end $$;

create or replace function gv_join(p_room text, p_name text)
returns table(id uuid, pkey text)
language plpgsql security definer set search_path = public as $$
begin
  if not exists(select 1 from rooms r where r.code = p_room) then raise exception 'Diesen Briefkasten gibt es nicht.'; end if;
  if (select count(*) from people pp where pp.room = p_room) >= 60 then raise exception 'Dieser Briefkasten ist voll.'; end if;
  return query insert into people(room, name) values (p_room, left(trim(p_name), 30)) returning people.id, people.pkey;
end $$;

create or replace function gv_state(p_room text, p_person uuid default null, p_pkey text default null)
returns json language plpgsql security definer set search_path = public stable as $$
declare r rooms; ok boolean;
begin
  select * into r from rooms where code = p_room;
  if not found then return json_build_object('exists', false); end if;
  ok := p_person is not null and gv_me_ok(p_room, p_person, p_pkey);
  return json_build_object(
    'exists', true, 'open', r.is_open, 'closed', r.is_closed, 'me_ok', ok,
    'inbox', case when ok then (select count(*) from posts where to_person = p_person) else 0 end,
    'people', coalesce((select json_agg(json_build_object('id', pp.id, 'name', pp.name,
                 'count', (select count(*) from posts po where po.to_person = pp.id)) order by pp.name)
               from people pp where pp.room = p_room), '[]'::json));
end $$;

create or replace function gv_send(p_room text, p_person uuid, p_pkey text, p_to uuid, p_a1 text, p_a2 text, p_sticker text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not gv_me_ok(p_room, p_person, p_pkey) then raise exception 'Du bist in diesem Briefkasten nicht angemeldet.'; end if;
  if (select is_closed from rooms where code = p_room) then raise exception 'Der Einwurf ist geschlossen.'; end if;
  if p_to = p_person then raise exception 'Fanpost an dich selbst geht leider nicht.'; end if;
  if not exists(select 1 from people where id = p_to and room = p_room) then raise exception 'Diese Person gibt es hier nicht.'; end if;
  insert into posts(room, to_person, from_person, a1, a2, sticker) values (p_room, p_to, p_person, trim(p_a1), coalesce(trim(p_a2), ''), coalesce(p_sticker, 'heart'));
end $$;

drop function if exists gv_inbox(text, uuid, text);
create function gv_inbox(p_room text, p_person uuid, p_pkey text)
returns table(a1 text, a2 text, sticker text, from_name text)
language plpgsql security definer set search_path = public stable as $$
begin
  if not gv_me_ok(p_room, p_person, p_pkey) then raise exception 'Du bist in diesem Briefkasten nicht angemeldet.'; end if;
  if not (select is_open from rooms where code = p_room) then return; end if;
  return query select po.a1, po.a2, po.sticker, pp.name from posts po left join people pp on pp.id = po.from_person
    where po.to_person = p_person order by po.k;
end $$;

create or replace function gv_admin_ok(p_room text, p_key text)
returns boolean language sql security definer set search_path = public stable as $$
  select exists(select 1 from rooms where code = p_room and admin_key = p_key);
$$;

create or replace function gv_admin_set(p_room text, p_key text, p_open boolean, p_closed boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not gv_admin_ok(p_room, p_key) then raise exception 'Moderationsschlüssel stimmt nicht.'; end if;
  update rooms set is_open = p_open, is_closed = p_closed where code = p_room;
end $$;

create or replace function gv_admin_remove(p_room text, p_key text, p_person uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not gv_admin_ok(p_room, p_key) then raise exception 'Moderationsschlüssel stimmt nicht.'; end if;
  delete from people where id = p_person and room = p_room;
end $$;

create or replace function gv_admin_reset(p_room text, p_key text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not gv_admin_ok(p_room, p_key) then raise exception 'Moderationsschlüssel stimmt nicht.'; end if;
  delete from people where room = p_room;
  update rooms set is_open = false, is_closed = false where code = p_room;
end $$;

-- Karte 10: eigene Briefe bis zum Schließen ansehen, ändern, löschen (nur mit dem persönlichen Schlüssel).
create or replace function gv_my_letters(p_room text, p_person uuid, p_pkey text)
returns table(letter_id uuid, to_person uuid, to_name text, a1 text, a2 text, sticker text)
language plpgsql security definer set search_path = public stable as $$
begin
  if not gv_me_ok(p_room, p_person, p_pkey) then raise exception 'Du bist in diesem Briefkasten nicht angemeldet.'; end if;
  return query select po.id, po.to_person, pp.name, po.a1, po.a2, po.sticker
    from posts po join people pp on pp.id = po.to_person
    where po.room = p_room and po.from_person = p_person order by pp.name, po.k;
end $$;

create or replace function gv_letter_check(p_room text, p_person uuid, p_pkey text, p_letter uuid)
returns void language plpgsql security definer set search_path = public stable as $$
begin
  if not gv_me_ok(p_room, p_person, p_pkey) then raise exception 'Du bist in diesem Briefkasten nicht angemeldet.'; end if;
  if (select is_closed from rooms where code = p_room) then raise exception 'Der Einwurf ist geschlossen.'; end if;
  if not exists(select 1 from posts where id = p_letter and room = p_room and from_person = p_person) then raise exception 'Das ist nicht dein Brief.'; end if;
end $$;

create or replace function gv_letter_update(p_room text, p_person uuid, p_pkey text, p_letter uuid, p_a1 text, p_a2 text, p_sticker text)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform gv_letter_check(p_room, p_person, p_pkey, p_letter);
  update posts set a1 = trim(p_a1), a2 = coalesce(trim(p_a2), ''), sticker = coalesce(p_sticker, 'heart') where id = p_letter;
end $$;

create or replace function gv_letter_delete(p_room text, p_person uuid, p_pkey text, p_letter uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform gv_letter_check(p_room, p_person, p_pkey, p_letter);
  delete from posts where id = p_letter;
end $$;

revoke execute on function gv_me_ok(text, uuid, text) from public, anon, authenticated;
grant execute on function gv_create_room(text), gv_join(text, text), gv_state(text, uuid, text),
  gv_send(text, uuid, text, uuid, text, text, text), gv_inbox(text, uuid, text),
  gv_admin_ok(text, text), gv_admin_set(text, text, boolean, boolean),
  gv_admin_remove(text, text, uuid), gv_admin_reset(text, text),
  gv_my_letters(text, uuid, text), gv_letter_update(text, uuid, text, uuid, text, text, text),
  gv_letter_delete(text, uuid, text, uuid) to anon, authenticated;
revoke execute on function gv_letter_check(text, uuid, text, uuid) from public, anon, authenticated;
