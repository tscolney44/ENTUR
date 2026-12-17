"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { createClient } from "@supabase/supabase-js";

const url=process.env.NEXT_PUBLIC_SUPABASE_URL??"";
const key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY??"";
const supabase=url&&key?createClient(url,key):null;

type HistoryRow={id:string;progress_seconds:number;duration_seconds:number|null;last_watched_at:string;movie:{id:string;title:string}|null;episode:{id:string;title:string;episode_number:number;seasons:{series:{title:string}}}|null};

export default function AccountPage(){
 const [email,setEmail]=useState(""),[history,setHistory]=useState<HistoryRow[]>([]),[watchlist,setWatchlist]=useState<{id:string;movie:{title:string}|null;series:{title:string}|null}[]>([]),[devices,setDevices]=useState<{id:string;platform:string;device_name:string|null;last_seen_at:string}[]>([]),[message,setMessage]=useState("Loading your account…");
 useEffect(()=>{if(!supabase)return;void(async()=>{
  const {data:{user}}=await supabase.auth.getUser();
  if(!user){setMessage("Sign in to view your account.");return}
  setEmail(user.email??"");
  const [h,l,d]=await Promise.all([
   supabase.from("watch_history").select("id,progress_seconds,duration_seconds,last_watched_at,movie:movies(id,title),episode:episodes(id,title,episode_number,seasons(series(title)))").eq("user_id",user.id).order("last_watched_at",{ascending:false}).limit(30),
   supabase.from("user_library").select("id,movie:movies(title),series:series(title)").eq("user_id",user.id).order("created_at",{ascending:false}),
   supabase.from("user_devices").select("id,platform,device_name,last_seen_at").eq("user_id",user.id).is("revoked_at",null).order("last_seen_at",{ascending:false})
  ]);
  setHistory((h.data??[]) as unknown as HistoryRow[]);
  setWatchlist((l.data??[]) as unknown as typeof watchlist);
  setDevices((d.data??[]) as typeof devices);
  setMessage("");
 })()},[]);
 async function signOut(){if(supabase){await supabase.auth.signOut();location.href="/"}}
 return <main className="content-detail"><Link href="/" className="muted">← ENTUR home</Link><div className="eyebrow" style={{marginTop:30}}>YOUR ENTUR</div><h1>Account</h1>{email?<p className="muted">{email}</p>:null}{message&&<p className="muted">{message}</p>}
 <section className="section"><h2>Continue watching</h2>{history.length?history.map(row=><div className="panel" key={row.id} style={{marginTop:10}}><strong>{row.movie?.title??(row.episode?.seasons?.series?.title+" — "+row.episode?.title)??"Your video"}</strong><div className="status">{Math.floor(row.progress_seconds/60)} min watched{row.duration_seconds?" of "+Math.floor(row.duration_seconds/60)+" min":""}</div></div>):<p className="muted">Your watch history will appear here.</p>}</section>
 <section className="section"><h2>My list</h2>{watchlist.length?watchlist.map(row=><div className="panel" key={row.id} style={{marginTop:10}}>{row.movie?.title??row.series?.title}</div>):<p className="muted">Your saved movies and series will appear here.</p>}</section>
 <section className="section"><h2>Registered devices</h2><p className="muted">{devices.length} of 10 device slots in use</p>{devices.map(d=><div className="panel" key={d.id} style={{marginTop:10}}><strong>{d.device_name??d.platform}</strong><div className="status">{d.platform} · Last active {new Date(d.last_seen_at).toLocaleString()}</div></div>)}</section>
 <button className="btn" onClick={signOut}>Sign out</button>
 </main>
}
