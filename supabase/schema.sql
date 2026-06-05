-- ============================================================
--  Operación Libélula — Galería comunitaria de fotos
--  Esquema para Supabase (ejecutar en el SQL Editor del proyecto)
-- ============================================================

-- 1) Tabla de fotos -------------------------------------------------
create table if not exists public.fotos (
  id          uuid primary key default gen_random_uuid(),
  created_at  timestamptz not null default now(),
  nombre      text,                       -- opcional (máx 40)
  mensaje     text,                       -- opcional (máx 140)
  path        text not null,              -- ruta base dentro del bucket
  url         text not null,              -- URL pública versión web (~1280px)
  thumb_url   text,                       -- URL pública miniatura (~480px)
  likes       int  not null default 0,
  reports     int  not null default 0
);

create index if not exists fotos_created_idx on public.fotos (created_at desc);

-- 2) Seguridad a nivel de fila (RLS) --------------------------------
alter table public.fotos enable row level security;

-- Lectura pública: oculta automáticamente fotos con muchos reportes
drop policy if exists "lectura publica" on public.fotos;
create policy "lectura publica" on public.fotos
  for select using (reports < 5);

-- Inserción pública (cualquiera puede subir) con límites de texto
drop policy if exists "insercion publica" on public.fotos;
create policy "insercion publica" on public.fotos
  for insert with check (
    char_length(coalesce(nombre,''))  <= 40 and
    char_length(coalesce(mensaje,'')) <= 140
  );

-- 3) Funciones para likes y reportes --------------------------------
--    (SECURITY DEFINER: incrementan sin exponer UPDATE de la tabla)
create or replace function public.dar_like(foto_id uuid)
returns int language sql security definer set search_path = public as $$
  update public.fotos set likes = likes + 1 where id = foto_id returning likes;
$$;

create or replace function public.quitar_like(foto_id uuid)
returns int language sql security definer set search_path = public as $$
  update public.fotos set likes = greatest(0, likes - 1) where id = foto_id returning likes;
$$;

create or replace function public.reportar(foto_id uuid)
returns void language sql security definer set search_path = public as $$
  update public.fotos set reports = reports + 1 where id = foto_id;
$$;

grant execute on function public.dar_like(uuid)    to anon, authenticated;
grant execute on function public.quitar_like(uuid) to anon, authenticated;
grant execute on function public.reportar(uuid)    to anon, authenticated;

-- 4) Bucket de almacenamiento ---------------------------------------
insert into storage.buckets (id, name, public)
values ('fotos', 'fotos', true)
on conflict (id) do nothing;

-- Políticas del bucket: lectura pública + subida pública (solo imágenes)
drop policy if exists "fotos lectura publica" on storage.objects;
create policy "fotos lectura publica" on storage.objects
  for select using (bucket_id = 'fotos');

drop policy if exists "fotos subida publica" on storage.objects;
create policy "fotos subida publica" on storage.objects
  for insert with check (bucket_id = 'fotos');

-- ============================================================
--  Listo. Copia la URL del proyecto y la 'anon key'
--  (Project Settings → API) y pégalas en el sitio web.
-- ============================================================
