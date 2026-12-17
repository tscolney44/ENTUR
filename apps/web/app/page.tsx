"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { createClient, SupabaseClient } from "@supabase/supabase-js";

type Movie = { id:string; title:string; synopsis:string|null; release_year:number|null; genres:string[]; poster_path:string; is_featured:boolean };
type Series = { id:string; title:string; synopsis:string|null; release_year:number|null; genres:string[]; poster_path:string; is_featured:boolean };

function getSupabase(): SupabaseClient | null {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  return url && key ? createClient(url, key) : null;
}

export default function Home() {
  const supabase = useMemo(getSupabase, []);
  const [movies,setMovies] = useState<Movie[]>([]);
  const [series,setSeries] = useState<Series[]>([]);
  const [email,setEmail] = useState("");
  const [password,setPassword] = useState("");
  const [user,setUser] = useState<string|null>(null);
  const [message,setMessage] = useState("");
  const [loading,setLoading] = useState(true);
  const [query,setQuery] = useState("");

  useEffect(() => {
    if (!supabase) { setLoading(false); return; }
    let active = true;
    void (async () => {
      const [{data:movieData,error:movieError},{data:seriesData},{data:{user:currentUser}}] = await Promise.all([
        supabase.from("movies").select("id,title,synopsis,release_year,genres,poster_path,is_featured").eq("status","published").order("is_featured",{ascending:false}).order("created_at",{ascending:false}),
        supabase.from("series").select("id,title,synopsis,release_year,genres,poster_path,is_featured").eq("status","published").order("is_featured",{ascending:false}).order("created_at",{ascending:false}),
        supabase.auth.getUser()
      ]);
      if (!active) return;
      if (!movieError && movieData) setMovies(movieData as Movie[]);
      if (seriesData) setSeries(seriesData as Series[]);
      setUser(currentUser?.email ?? null);
      setLoading(false);
    })();
    const {data:{subscription}} = supabase.auth.onAuthStateChange((_event,session) => setUser(session?.user.email ?? null));
    return () => { active=false; subscription.unsubscribe(); };
  },[supabase]);

  async function signIn(event:FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!supabase) return;
    setMessage("Signing in…");
    const {error} = await supabase.auth.signInWithPassword({email,password});
    setMessage(error?.message ?? "Signed in successfully.");
  }
  async function signUp() {
    if (!supabase) return;
    setMessage("Creating your account…");
    const {error} = await supabase.auth.signUp({email,password});
    setMessage(error?.message ?? "Account created. Check your email if confirmation is enabled.");
  }
  async function signInGoogle() {\n    if (!supabase) return;\n    const { error } = await supabase.auth.signInWithOAuth({ provider: "google", options: { redirectTo: window.location.origin } });\n    if (error) setMessage(error.message);\n  }\n  async function signOut() {
    if (!supabase) return;
    await supabase.auth.signOut();
    setMessage("Signed out.");
  }

  const filteredMovies = movies.filter(item => item.title.toLowerCase().includes(query.toLowerCase()));
  const filteredSeries = series.filter(item => item.title.toLowerCase().includes(query.toLowerCase()));

  return <main>
    <header className="shell topbar">
      <Link className="brand" href="/">ENTUR</Link>
      <nav className="nav"><a href="#movies">Movies</a><a href="#series">Series</a><a href="/account">My account</a><a href="/admin">Studio</a></nav>
      <span className="muted" style={{fontSize:13}}>{user ? user : "Mizo stories. One home."}</span>
    </header>
    <section className="shell hero">
      <div className="hero-copy">
        <div className="eyebrow">A home for Mizo entertainment</div>
        <h1>Stories that<br/>feel like home.</h1>
        <p>Discover Mizo-dubbed movies and series in one place. Choose your streaming quality and continue watching across your devices.</p>
        <div className="actions"><a className="btn primary" href="#movies">Explore movies</a><a className="btn" href="#account">Sign in to watch</a></div>
      </div>
    </section>
    <section className="shell section">
      <div className="section-head"><h2>Find your next story</h2><span className="muted">{movies.length+series.length} titles</span></div>
      <input aria-label="Search titles" placeholder="Search movies and series…" value={query} onChange={e=>setQuery(e.target.value)} style={{width:"100%",maxWidth:520,background:"#111722",border:"1px solid var(--line)",borderRadius:8,padding:13,color:"white"}}/>
    </section>
    <section id="movies" className="shell section">
      <div className="section-head"><h2>Movies</h2><span className="muted">Mizo dubbed</span></div>
      {loading ? <p className="muted">Loading catalogue…</p> : filteredMovies.length ? <div className="grid">{filteredMovies.map(item=><Link href={`/watch/movie/${item.id}`} key={item.id}><div className="poster"><span className="poster-title">{item.title}</span></div><div className="card-meta">{item.release_year ?? "Movie"} · {item.genres?.slice(0,2).join(" / ")}</div></Link>)}</div> : <div className="empty">{supabase ? "No published movies yet. Add your first movie from the ENTUR admin tools when they are ready." : "Connect the Supabase project to load the live ENTUR catalogue."}</div>}
    </section>
    <section id="series" className="shell section">
      <div className="section-head"><h2>Series</h2><span className="muted">Watch episode by episode</span></div>
      {filteredSeries.length ? <div className="grid">{filteredSeries.map(item=><Link href={`/series/${item.id}`} key={item.id}><div className="poster"><span className="poster-title">{item.title}</span></div><div className="card-meta">{item.release_year ?? "Series"} · {item.genres?.slice(0,2).join(" / ")}</div></Link>)}</div> : <div className="empty">No published series yet.</div>}
    </section>
    <section id="account" className="shell section">
      <div className="panel">
        <div className="section-head"><h2>Your ENTUR account</h2>{user && <button className="btn" onClick={signOut}>Sign out</button>}</div>
        {user ? <p className="muted">Signed in as {user}. Your watch history and watchlist will be available here as those features are connected.</p> : <form className="auth-form" onSubmit={signIn}><input type="email" required placeholder="Email address" value={email} onChange={e=>setEmail(e.target.value)}/><input type="password" required minLength={6} placeholder="Password" value={password} onChange={e=>setPassword(e.target.value)}/><button className="btn primary" type="submit" disabled={!supabase}>Sign in</button><button className="btn" type="button" onClick={signUp} disabled={!supabase}>Create account</button><button className="btn" type="button" onClick={signInGoogle} disabled={!supabase}>Continue with Google</button></form>}
        <div className="status">{message || (!supabase ? "Supabase configuration is needed before account access can work." : "Google sign-in will be enabled after OAuth credentials are configured.")}</div>
      </div>
    </section>
    <footer className="shell footer">ENTUR · Mizo-dubbed entertainment · Built for phone, tablet, TV and web.</footer>
  </main>;
}
