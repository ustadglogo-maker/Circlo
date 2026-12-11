import {useEffect,useState} from "react";
import Revenue from "./admin/Revenue";
import Ads from "./admin/Ads";
import Reach from "./admin/Reach";
type Page="revenue"|"ads"|"reach";
export default function App(){
 const [page,setPage]=useState<Page>("revenue");
 const [account,setAccount]=useState("");
 const [error,setError]=useState("");
 useEffect(()=>{let live=true;fetch("/api/admin/session",{credentials:"include"}).then(async r=>{if(!r.ok)throw new Error("Admin access required. Sign in through your protected admin session.");return r.json() as Promise<{accountId:string}>;}).then(v=>{if(live)setAccount(v.accountId);}).catch(e=>{if(live)setError(e instanceof Error?e.message:"Could not verify admin session.");});return()=>{live=false};},[]);
 return <div className="shell">
  <header className="topbar"><div className="brand-mark">C</div><div><strong>Circlo</strong><small>Admin control</small></div><span className="admin-pill">ADMIN</span></header>
  {!account?<main className="content">{error?<div className="card"><h2>Admin session required</h2><p className="muted">{error}</p></div>:<div className="card"><p className="muted">Verifying secure admin session…</p></div>}</main>:<>
   <nav className="tabs" aria-label="Admin sections">
    {(["revenue","ads","reach"] as Page[]).map(p=><button key={p} className={page===p?"tab active":"tab"} onClick={()=>setPage(p)}>{p==="revenue"?"Revenue":p==="ads"?"Ads":"Reach"}</button>)}
   </nav>
   <main className="content">{page==="revenue"?<Revenue account={account}/>:page==="ads"?<Ads account={account}/>:<Reach account={account}/>}</main>
  </>}
  <footer>Circlo · Secure administration</footer>
 </div>;
}