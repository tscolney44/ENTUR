"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { createClient } from "@supabase/supabase-js";

type Episode={id:string;episode_number:number;title:string;synopsis:string|null;duration_seconds:number|null};
type Season={id:string;season_number:number;title:string|null;episodes:Episode[]};
type SeriesInfo={id:string;title:string;synopsis:string|null;release_year:number|null;genres:string[]};

const url=process.env.NEXT_PUBLIC_SUPABASE_URL??"";
const key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY??"";
const supabase=url&&key?createClient(url,key):null;

export default function SeriesDetail({params}:{params:Promise<{id:string}>}){
 const [id,setId]=useState("");
 const [series,setSeries]=useState<SeriesInfo|null>(null);
 const [seasons,setSeasons]=useState<Season[]>([]);
 const [message,setMessage]=useState("Loading series…");
 useEffect(()=>{void params.then(p=>setId(p.id))},[params]);
 useEffect(()=>{if(!id||!supabase)return;void(async()=>{
  const {data,error}=await supabase.from("series").select("id,title,synopsis,release_year,genres").eq("id",id).eq("status","published").maybeSingle();
  if(error||!data){setMessage("This series is not available.");return}
  setSeries(data as SeriesInfo);
  const {data:seasonRows}=await supabase.from("seasons").select("id,season_number,title,episodes(id,episode_number,title,synopsis,duration_seconds)").eq("series_id",id).eq("status","published").order("season_number");
  setSeasons(((seasonRows??[]) as unknown as Season[]).map(s=>({...s,episodes:(s.episodes??[]).sort((a,b)=>a.episode_number-b.episode_number)})));
  setMessage("");
 })()},[id]);
 return <main className="content-detail"><Link href="/" className="muted">← Back to ENTUR</Link>
 {series?<><div className="eyebrow" style={{marginTop:30}}>ENTUR SERIES</div><h1>{series.title}</h1><p className="muted">{series.release_year??""} · {series.genres?.join(" / ")}</p><p style={{lineHeight:1.7,maxWidth:720}}>{series.synopsis}</p>
 {seasons.map(season=><section className="section" key={season.id}><h2>{"Season "+season.season_number+(season.title?": "+season.title:"")}</h2><div style={{display:"grid",gap:10,marginTop:15}}>{season.episodes.map(ep=><Link className="panel" key={ep.id} href={"/watch/episode/"+ep.id}><strong>{"Episode "+ep.episode_number+": "+ep.title}</strong><div className="status">{ep.synopsis??"Mizo-dubbed episode"}{ep.duration_seconds?" · "+Math.round(ep.duration_seconds/60)+" min":""}</div></Link>)}</div></section>)}
 </>:<p className="muted">{message}</p>}
 </main>
}
