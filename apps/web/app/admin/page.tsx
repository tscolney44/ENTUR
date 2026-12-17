"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { createClient } from "@supabase/supabase-js";

const url=process.env.NEXT_PUBLIC_SUPABASE_URL??"";
const key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY??"";
const supabase=url&&key?createClient(url,key):null;

export default function AdminPage(){
 const [ready,setReady]=useState(false),[allowed,setAllowed]=useState(false),[userId,setUserId]=useState("");
 const [kind,setKind]=useState<"movie"|"series">("movie");
 const [title,setTitle]=useState(""),[synopsis,setSynopsis]=useState(""),[year,setYear]=useState(""),[duration,setDuration]=useState("");
 const [genres,setGenres]=useState("Drama, Action"),[poster,setPoster]=useState(""),[featured,setFeatured]=useState(false),[message,setMessage]=useState("");
 const client=useMemo(()=>supabase,[]);
 useEffect(()=>{if(!client)return;void(async()=>{
  const {data:{user}}=await client.auth.getUser();
  if(user){setUserId(user.id);const {data}=await client.from("user_roles").select("role").eq("user_id",user.id);setAllowed((data??[]).some(r=>r.role==="owner"||r.role==="moderator"));}
  setReady(true);
 })()},[client]);
 async function save(event:FormEvent<HTMLFormElement>){
  event.preventDefault();if(!client||!userId)return;
  setMessage("Saving draft…");
  const common={title:title.trim(),synopsis:synopsis.trim()||null,release_year:year?Number(year):null,genres:genres.split(",").map(s=>s.trim()).filter(Boolean),poster_path:poster.trim(),is_featured:featured,status:"draft",created_by:userId,updated_by:userId};
  const result=kind==="movie"
   ? await client.from("movies").insert({...common,duration_seconds:duration?Number(duration):null}).select("id").single()
   : await client.from("series").insert(common).select("id").single();
  if(result.error){setMessage(result.error.message);return;}
  setMessage("Draft saved. Reference: "+result.data.id);
  setTitle("");setSynopsis("");setYear("");setDuration("");setPoster("");
 }
 if(!ready)return <main className="content-detail"><p className="muted">Checking admin access…</p></main>;
 if(!allowed)return <main className="content-detail"><Link href="/" className="muted">← ENTUR home</Link><h1>Admin access required</h1><p className="muted">Sign in with the first registered ENTUR owner account or an approved moderator account.</p></main>;
 return <main className="content-detail"><Link href="/" className="muted">← ENTUR home</Link><div className="eyebrow" style={{marginTop:30}}>ENTUR STUDIO</div><h1>Content management</h1><p className="muted">Create catalogue drafts. A draft is not visible to viewers until its required video is uploaded, verified, and published.</p>
 <div className="quality"><button aria-pressed={kind==="movie"} onClick={()=>setKind("movie")}>Movie</button><button aria-pressed={kind==="series"} onClick={()=>setKind("series")}>Series</button></div>
 <form onSubmit={save} className="panel" style={{display:"grid",gap:12,marginTop:18}}>
  <label>Title<input required value={title} onChange={e=>setTitle(e.target.value)} placeholder="Content title" style={field}/></label>
  <label>Synopsis<textarea value={synopsis} onChange={e=>setSynopsis(e.target.value)} rows={4} style={field}/></label>
  <label>Poster storage path<input required value={poster} onChange={e=>setPoster(e.target.value)} placeholder="poster-file-path" style={field}/></label>
  <label>Release year<input type="number" min="1888" max="2200" value={year} onChange={e=>setYear(e.target.value)} style={field}/></label>
  {kind==="movie"&&<label>Duration (seconds)<input type="number" min="1" value={duration} onChange={e=>setDuration(e.target.value)} style={field}/></label>}
  <label>Genres (comma separated)<input value={genres} onChange={e=>setGenres(e.target.value)} style={field}/></label>
  <label style={{display:"flex",alignItems:"center",gap:8}}><input type="checkbox" checked={featured} onChange={e=>setFeatured(e.target.checked)}/> Feature on home page</label>
  <button className="btn primary" type="submit">Save {kind} draft</button><p className="status">{message}</p>
 </form>
 <p className="status">Video upload, poster upload, editing, season/episode management, publishing, and audit-history tools are being added in the next admin stage.</p>
 </main>
}
const field={display:"block",width:"100%",marginTop:6,padding:12,borderRadius:8,border:"1px solid var(--line)",background:"#0b1018",color:"white"} as const;
