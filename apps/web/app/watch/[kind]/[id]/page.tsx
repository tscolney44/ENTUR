"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { createClient } from "@supabase/supabase-js";

type Quality = { id:string; quality:"240p"|"480p"|"720p" };
const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? "";
const supabase = supabaseUrl && supabaseKey ? createClient(supabaseUrl,supabaseKey) : null;

export default function WatchPage({params}:{params:Promise<{kind:string;id:string}>}) {
  const [content,setContent] = useState<{kind:string;id:string}|null>(null);
  const [qualities,setQualities] = useState<Quality[]>([]);
  const [selected,setSelected] = useState<string>("");
  const [url,setUrl] = useState("");
  const [message,setMessage] = useState("Loading available video qualities…");
  useEffect(()=>{void params.then(setContent)},[params]);
  useEffect(()=>{
    if(!content || !supabase) return;
    void (async()=>{
      const {data:{session}} = await supabase.auth.getSession();
      const response = await fetch(`${supabaseUrl}/functions/v1/video-access`,{
        method:"POST",
        headers:{"Content-Type":"application/json",apikey:supabaseKey,Authorization:`Bearer ${session?.access_token ?? supabaseKey}`},
        body:JSON.stringify({action:"qualities",contentType:content.kind,contentId:content.id})
      });
      const data = await response.json();
      if(!response.ok){setMessage(data.error ?? "Could not load video qualities.");return;}
      const available = (data.qualities ?? []) as Quality[];
      setQualities(available);
      const preferred = available.find(q=>q.quality==="720p") ?? available.find(q=>q.quality==="480p") ?? available[0];
      if(preferred) setSelected(preferred.id);
      else setMessage("This title has no ready video files yet.");
    })();
  },[content]);
  async function play(){
    if(!supabase || !selected) return;
    const {data:{session}} = await supabase.auth.getSession();
    if(!session){setMessage("Please sign in to stream ENTUR content.");return;}
    setMessage("Preparing secure playback…");
    const response=await fetch(`${supabaseUrl}/functions/v1/video-access`,{method:"POST",headers:{"Content-Type":"application/json",apikey:supabaseKey,Authorization:`Bearer ${session.access_token}`},body:JSON.stringify({action:"playback",videoFileId:selected})});
    const data=await response.json();
    if(!response.ok){setMessage(data.error ?? "Playback could not start.");return;}
    setUrl(data.url);
    setMessage("Playing. Your selected quality is active.");
  }
  return <main className="content-detail"><Link href="/" className="muted">← Back to ENTUR</Link><div className="eyebrow" style={{marginTop:32}}>ENTUR PLAYER</div><h1>Watch on ENTUR</h1><p className="muted">Choose the video quality available for this title.</p>
    {url ? <video controls autoPlay playsInline src={url}/> : <div className="empty">Your video will appear here after you sign in and start playback.</div>}
    <h3>Video quality</h3><div className="quality">{qualities.map(q=><button key={q.id} aria-pressed={selected===q.id} onClick={()=>{setSelected(q.id);setUrl("");}}>{q.quality==="720p"?"HD · 720p":q.quality==="480p"?"SD · 480p":"LOW · 240p"}</button>)}</div>
    <div className="actions"><button className="btn primary" disabled={!selected} onClick={play}>Play</button></div><p className="status">{message}</p>
  </main>;
}
