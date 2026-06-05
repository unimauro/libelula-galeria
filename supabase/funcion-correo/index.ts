// ============================================================
//  (OPCIONAL) Edge Function de Supabase
//  Envía un correo cuando alguien sube una foto nueva.
//  Se dispara con un Database Webhook (INSERT en public.fotos).
//
//  Pasos:
//   1) Crea una cuenta gratis en https://resend.com y obtén una API key.
//   2) supabase functions deploy aviso-foto
//   3) supabase secrets set RESEND_API_KEY=...  AVISO_EMAIL=tu@correo.com
//   4) En Supabase → Database → Webhooks: nuevo webhook en INSERT de
//      public.fotos que llame a esta función.
//
//  Es totalmente opcional: la galería funciona sin esto.
// ============================================================
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

serve(async (req) => {
  try {
    const { record } = await req.json();
    const apiKey = Deno.env.get("RESEND_API_KEY");
    const para = Deno.env.get("AVISO_EMAIL");
    if (!apiKey || !para) return new Response("faltan secrets", { status: 200 });

    const nombre = record?.nombre || "Alguien";
    const mensaje = record?.mensaje || "(sin mensaje)";
    const url = record?.url || "";

    await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { "Authorization": `Bearer ${apiKey}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        from: "Operación Libélula <onboarding@resend.dev>",
        to: [para],
        subject: `🐉 Nueva foto de ${nombre} en la galería`,
        html: `<p><b>${nombre}</b> subió una foto.</p>
               <p>${mensaje}</p>
               <p><img src="${url}" width="320" style="border-radius:12px"></p>
               <p><a href="https://unimauro.github.io/libelula/#galeria">Ver la galería</a></p>`,
      }),
    });
    return new Response("ok", { status: 200 });
  } catch (e) {
    return new Response("error: " + e.message, { status: 200 });
  }
});
