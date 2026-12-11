export type RevenueKey = "gifts_tips"|"subscriptions"|"memberships"|"boosts_promotions"|"coin_sales"|"verification"|"pay_to_view";
export type RevenueSetting = {setting_key:RevenueKey;percentage:number;enabled:number};
export type Campaign = {id:string;name:string;status:string;advertiser_id:string;total_budget_minor:number;currency:string;starts_at:number|null;ends_at:number|null};
export type ReachSetting = {setting_key:string;setting_value:string};
const cache = new Map<string, unknown>();
function cacheKey(account:string,path:string){return `circlo:${account}:${path}`;}
export async function loadCached<T>(account:string,path:string):Promise<T>{
  const key=cacheKey(account,path);
  const mem=cache.get(key) as T|undefined;
  if(mem!==undefined) return mem;
  try { const raw=localStorage.getItem(key); if(raw){const parsed=JSON.parse(raw) as T;cache.set(key,parsed);return parsed;} } catch {}
  return fetchData<T>(account,path);
}
export async function fetchData<T>(account:string,path:string):Promise<T>{
  const response=await fetch(path,{credentials:"include",headers:{"X-Circlo-Account":account}});
  if(!response.ok) throw new Error(response.status===401||response.status===403?"Admin access required.":"Could not load data. Retry.");
  const data=await response.json() as T;
  const key=cacheKey(account,path);cache.set(key,data);
  try{localStorage.setItem(key,JSON.stringify(data));}catch{}
  return data;
}
export async function mutate<T>(account:string,path:string,body:unknown):Promise<T>{
  const response=await fetch(path,{method:"PATCH",credentials:"include",headers:{"Content-Type":"application/json","X-Circlo-Account":account},body:JSON.stringify(body)});
  if(!response.ok){const payload:unknown=await response.json().catch(()=>null);const message=payload&&typeof payload==="object"&&"error" in payload&&typeof payload.error==="string"?payload.error:"Save failed. Please retry.";throw new Error(message);}
  const data=await response.json() as T;
  const key=cacheKey(account,path);cache.set(key,data);try{localStorage.setItem(key,JSON.stringify(data));}catch{}
  return data;
}
export function readAccountId(){return document.documentElement.dataset.accountId||"current";}