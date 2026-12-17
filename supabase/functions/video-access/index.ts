import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: cors });

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceKey) return json({ error: "Backend is not configured" }, 500);

  const authHeader = req.headers.get("Authorization") ?? "";
  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const admin = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  let body: Record<string, unknown>;
  try { body = await req.json(); } catch { return json({ error: "Invalid JSON body" }, 400); }

  if (body.action === "qualities") {
    const contentType = body.contentType;
    const contentId = body.contentId;
    if (!["movie", "episode"].includes(String(contentType)) || typeof contentId !== "string") {
      return json({ error: "A valid content type and ID are required" }, 400);
    }

    const parent = contentType === "movie"
      ? await admin.from("movies").select("id").eq("id", contentId).eq("status", "published").maybeSingle()
      : await admin.from("episodes").select("id, seasons!inner(series!inner(status))").eq("id", contentId).eq("status", "published").maybeSingle();
    if (parent.error || !parent.data) return json({ error: "Title not found or not published" }, 404);
    if (contentType === "episode") {
      const season = parent.data.seasons as unknown as { series: { status: string } };
      if (season?.series?.status !== "published") return json({ error: "Series is not published" }, 404);
    }

    const query = admin.from("video_files").select("id,quality").eq("status", "ready");
    const { data, error } = contentType === "movie"
      ? await query.eq("movie_id", contentId).order("quality", { ascending: false })
      : await query.eq("episode_id", contentId).order("quality", { ascending: false });
    if (error) return json({ error: "Could not load available qualities" }, 500);
    return json({ qualities: data ?? [] });
  }

  if (body.action !== "playback" || typeof body.videoFileId !== "string") {
    return json({ error: "Unsupported action" }, 400);
  }

  const { data: { user }, error: authError } = await userClient.auth.getUser();
  if (authError || !user) return json({ error: "Sign in to stream ENTUR content" }, 401);

  const { data: file, error: fileError } = await admin
    .from("video_files")
    .select("id,quality,voiddrive_account,voiddrive_file_id,movie_id,episode_id,status")
    .eq("id", body.videoFileId)
    .eq("status", "ready")
    .maybeSingle();
  if (fileError || !file) return json({ error: "Video version is not available" }, 404);

  if (file.movie_id) {
    const { data } = await admin.from("movies").select("id").eq("id", file.movie_id).eq("status", "published").maybeSingle();
    if (!data) return json({ error: "Movie is not published" }, 404);
  } else if (file.episode_id) {
    const { data } = await admin.from("episodes").select("id,seasons!inner(series!inner(status))").eq("id", file.episode_id).eq("status", "published").maybeSingle();
    const season = data?.seasons as unknown as { series: { status: string } } | undefined;
    if (!data || season?.series?.status !== "published") return json({ error: "Episode is not published" }, 404);
  } else {
    return json({ error: "Video is not linked to published content" }, 404);
  }

  const { data: apiKey, error: keyError } = await admin.rpc("entur_get_voiddrive_key", {
    p_account: file.voiddrive_account,
  });
  if (keyError || typeof apiKey !== "string" || !apiKey) {
    console.error("VoidDrive credential lookup failed", keyError?.message);
    return json({ error: "Video service is not configured" }, 503);
  }

  const providerResponse = await fetch(
    `https://api.voiddrive.org/v1/files/${encodeURIComponent(file.voiddrive_file_id)}/download-url`,
    { headers: { "X-API-Key": apiKey, "Accept": "application/json" } },
  );
  if (!providerResponse.ok) {
    console.error("VoidDrive download URL request failed", providerResponse.status);
    return json({ error: "Video provider could not prepare playback" }, 502);
  }
  const providerData = await providerResponse.json();
  const playbackUrl = providerData.url ?? providerData.download_url ?? providerData.signed_url;
  if (typeof playbackUrl !== "string" || !playbackUrl.startsWith("https://")) {
    console.error("VoidDrive returned an unexpected download URL response");
    return json({ error: "Video provider returned an invalid playback URL" }, 502);
  }

  return json({ url: playbackUrl, quality: file.quality });
});
