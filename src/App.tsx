import {useState} from "react";
import Revenue from "./admin/Revenue";
import Ads from "./admin/Ads";
import Reach from "./admin/Reach";
type Page="revenue"|"ads"|"reach";
export default function App(){
 const [page,setPage]=useState<Page>("revenue");
 const [account]=useState("current");
 return <div className="shell">
  <header className="topbar"><div className="brand-mark">C</div><div><strong>Circlo</strong><small>Admin control</small></div><span className="admin-pill">ADMIN</span></header>
  <nav className="tabs" aria-label="Admin sections">
   {(["revenue","ads","reach"] as Page[]).map(p=><button key={p} className={page===p?"tab active":"tab"} onClick={()=>setPage(p)}>{p==="revenue"?"Revenue":p==="ads"?"Ads":"Reach"}</button>)}
  </nav>
  <main className="content">{page==="revenue"?<Revenue account={account}/>:page==="ads"?<Ads account={account}/>:<Reach account={account}/>}</main>
  <footer>Circlo · Secure administration</footer>
 </div>;
}