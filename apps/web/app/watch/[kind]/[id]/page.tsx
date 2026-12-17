"use client";

import { useEffect, useRef, useState } from "react";
import type { SyntheticEvent } from "react";
import Link from "next/link";
import { createClient } from "@supabase/supabase-js";

type Quality = { id: string; quality: "240p" | "480p" | "720p" };
const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? "";
const supabase = supabaseUrl && supabaseKey ? createClient(supabaseUrl, supabaseKey) : null;

export default function WatchPage({ params }: { params: Promise<{ kind: string; id: string }> }) {
  const [content, setContent] = useState<{ kind: string; id: string } | null>(null);
  const [qualities, setQualities] = useState<Quality[]>([]);
  const [selected, setSelected] = useState("");
  const [url, setUrl] = useState("");
  const [message, setMessage] = useState("Loading available video qualities…");
  const [inList, setInList] = useState(false);
  const lastSaved = useRef(0);

  useEffect(() => { void params.then(setContent); }, [params]);

  useEffect(() => {
    if (!content || !supabase) return;
    void (async () => {
      const { data: { session } } = await supabase.auth.getSession();
      if (session && content.kind === "movie") {
        const { data } = await supabase.from("user_library").select("id")
          .eq("user_id", session.user.id).eq("movie_id", content.id).maybeSingle();
        setInList(!!data);
      }
      const response = await fetch(supabaseUrl + "/functions/v1/video-access", {
        method: "POST",
        headers: { "Content-Type": "application/json", apikey: supabaseKey, Authorization: "Bearer " + (session?.access_token ?? supabaseKey) },
        body: JSON.stringify({ action: "qualities", contentType: content.kind, contentId: content.id }),
      });
      const data = await response.json();
      if (!response.ok) { setMessage(data.error ?? "Could not load video qualities."); return; }
      const available = (data.qualities ?? []) as Quality[];
      setQualities(available);
      const preferred = available.find(q => q.quality === "720p") ?? available.find(q => q.quality === "480p") ?? available[0];
      if (preferred) setSelected(preferred.id);
      else setMessage("This title has no ready video files yet.");
    })();
  }, [content]);

  async function saveProgress(event: SyntheticEvent<HTMLVideoElement>) {
    if (!supabase || !content) return;
    const video = event.currentTarget;
    if (!Number.isFinite(video.currentTime) || video.currentTime < 1) return;
    const now = Date.now();
    if (now - lastSaved.current < 15000) return;
    lastSaved.current = now;
    const { data: { session } } = await supabase.auth.getSession();
    if (!session) return;
    const identity = content.kind === "movie" ? "movie_id" : "episode_id";
    const { data: existing } = await supabase.from("watch_history").select("id")
      .eq("user_id", session.user.id).eq(identity, content.id).maybeSingle();
    const values = {
      user_id: session.user.id,
      movie_id: content.kind === "movie" ? content.id : null,
      episode_id: content.kind === "episode" ? content.id : null,
      progress_seconds: Math.floor(video.currentTime),
      duration_seconds: Number.isFinite(video.duration) ? Math.floor(video.duration) : null,
      last_watched_at: new Date().toISOString(),
      completed_at: Number.isFinite(video.duration) && video.duration > 0 && video.currentTime / video.duration >= 0.95
        ? new Date().toISOString() : null,
    };
    if (existing) await supabase.from("watch_history").update(values).eq("id", existing.id);
    else await supabase.from("watch_history").insert(values);
  }

  async function toggleList() {
    if (!supabase || !content || content.kind !== "movie") return;
    const { data: { session } } = await supabase.auth.getSession();
    if (!session) { setMessage("Sign in to save titles to My List."); return; }
    if (inList) {
      const { data: row } = await supabase.from("user_library").select("id")
        .eq("user_id", session.user.id).eq("movie_id", content.id).maybeSingle();
      if (row) await supabase.from("user_library").delete().eq("id", row.id);
      setInList(false);
    } else {
      const { error } = await supabase.from("user_library").insert({ user_id: session.user.id, movie_id: content.id });
      if (error) { setMessage(error.message); return; }
      setInList(true);
    }
  }

  async function play() {
    if (!supabase || !selected) return;
    const { data: { session } } = await supabase.auth.getSession();
    if (!session) { setMessage("Please sign in to stream ENTUR content."); return; }
    setMessage("Preparing secure playback…");
    const response = await fetch(supabaseUrl + "/functions/v1/video-access", {
      method: "POST",
      headers: { "Content-Type": "application/json", apikey: supabaseKey, Authorization: "Bearer " + session.access_token },
      body: JSON.stringify({ action: "playback", videoFileId: selected }),
    });
    const data = await response.json();
    if (!response.ok) { setMessage(data.error ?? "Playback could not start."); return; }
    setUrl(data.url);
    setMessage("Playing. Your selected quality is active.");
  }

  return <main className="content-detail">
    <Link href="/" className="muted">← Back to ENTUR</Link>
    <div className="eyebrow" style={{ marginTop: 32 }}>ENTUR PLAYER</div>
    <h1>Watch on ENTUR</h1>
    <p className="muted">Choose the video quality available for this title.</p>
    {url ? <video controls autoPlay playsInline src={url} onTimeUpdate={saveProgress} onPause={saveProgress} onEnded={saveProgress} />
      : <div className="empty">Your video will appear here after you sign in and start playback.</div>}
    <h3>Video quality</h3>
    <div className="quality">{qualities.map(q => <button key={q.id} aria-pressed={selected === q.id} onClick={() => { setSelected(q.id); setUrl(""); }}>
      {q.quality === "720p" ? "HD · 720p" : q.quality === "480p" ? "SD · 480p" : "LOW · 240p"}
    </button>)}</div>
    <div className="actions">
      <button className="btn primary" disabled={!selected} onClick={play}>Play</button>
      {content?.kind === "movie" && <button className="btn" onClick={toggleList}>{inList ? "Remove from My List" : "＋ My List"}</button>}
    </div>
    <p className="status">{message}</p>
  </main>;
}
