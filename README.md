# 🐉 Operación Libélula — Galería comunitaria

Backend (Supabase) para la sección **"Sube tu foto"** de la página
[unimauro.github.io/libelula](https://unimauro.github.io/libelula/).

Permite que cualquier persona suba una foto (su origami terminado, una
libélula que vio, etc.), que aparezca **al instante** en la página, se pueda
**agrandar**, **valorar con ❤️** y **compartir en redes**.

> GitHub Pages es estático, así que las fotos se guardan en **Supabase Storage**
> y los datos/likes en **Postgres**. La página estática habla directo con
> Supabase usando la `anon key` (pública y segura, protegida por reglas RLS).
> **No se necesita Vercel ni servidor propio.** Todo en capa gratuita.

## 🚀 Puesta en marcha (5 minutos)

1. Entra a <https://supabase.com> → **New project** (gratis). Elige un nombre
   (ej. `libelula`) y guarda la contraseña de la base de datos.
2. En el panel del proyecto, abre **SQL Editor** → **New query**, pega todo el
   contenido de [`supabase/schema.sql`](supabase/schema.sql) y dale **Run**.
   Esto crea la tabla `fotos`, las reglas de seguridad, las funciones de
   likes/reportes y el bucket `fotos`.
3. Ve a **Project Settings → API** y copia dos valores:
   - **Project URL** (ej. `https://xxxxx.supabase.co`)
   - **anon public key** (una cadena larga `eyJ...`)
4. Pega esos dos valores en el sitio web, en el archivo
   `config.js` del repo [`unimauro/libelula`](https://github.com/unimauro/libelula):
   ```js
   window.LIBELULA_SUPABASE = {
     url:     "https://xxxxx.supabase.co",
     anonKey: "eyJ..."
   };
   ```
   ¡Listo! La galería empieza a funcionar.

## 🛡️ Seguridad y moderación

- Solo se aceptan **imágenes** y con un **límite de tamaño** (configurable en el sitio).
- Texto limitado: nombre ≤ 40 y mensaje ≤ 140 caracteres.
- **Auto-ocultar**: una foto con **5 o más reportes** deja de mostrarse
  (regla RLS `reports < 5`), sin que tengas que hacer nada.
- Para **borrar** una foto a mano: Supabase → **Table editor → fotos** (borra la
  fila) y **Storage → fotos** (borra el archivo).

## 📧 (Opcional) Aviso por correo cuando alguien sube una foto

Ver [`supabase/funcion-correo/`](supabase/funcion-correo/) — una Edge Function de
Supabase que envía un correo con [Resend](https://resend.com) (también gratis).
Es opcional; la galería funciona perfecto sin esto.

## 🧩 Estructura

```
supabase/
  schema.sql          ← esquema + RLS + funciones + bucket
  funcion-correo/     ← (opcional) Edge Function de aviso por correo
```
