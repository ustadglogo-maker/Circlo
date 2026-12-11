import {createRemoteJWKSet,jwtVerify} from "jose";
export interface Env {DB:D1Database;MEDIA:R2Bucket;ACCESS_TEAM_DOMAIN:string;ACCESS_AUD:string}
export async function requireAdmin(request:Request,env:Env){
 const token=request.headers.get("Cf-Access-Jwt-Assertion");
 if(!token||!env.ACCESS_TEAM_DOMAIN||!env.ACCESS_AUD||env.ACCESS_TEAM_DOMAIN.startsWith("YOUR_"))throw new Response("Admin access required.",{status:401});
 const issuer=env.ACCESS_TEAM_DOMAIN.startsWith("https://")?env.ACCESS_TEAM_DOMAIN:`https://${env.ACCESS_TEAM_DOMAIN}`;
 const jwks=createRemoteJWKSet(new URL(`${issuer}/cdn-cgi/access/certs`));
 let email:string;
 try{const verified=await jwtVerify(token,jwks,{issuer,audience:env.ACCESS_AUD});email=String(verified.payload.email||"").toLowerCase();if(!email)throw new Error("Missing email");}
 catch{throw new Response("Invalid admin session.",{status:401});}
 const user=await env.DB.prepare("SELECT id FROM users WHERE lower(email)=? AND account_status='active'").bind(email).first<{id:string}>();
 if(!user)throw new Response("Admin account not found.",{status:403});
 const role=await env.DB.prepare("SELECT 1 AS ok FROM user_roles WHERE user_id=? AND role IN ('admin','owner') LIMIT 1").bind(user.id).first();
 if(!role)throw new Response("Admin role required.",{status:403});
 return {id:user.id,email};
}
export const json=(data:unknown,status=200)=>new Response(JSON.stringify(data),{status,headers:{"Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store","X-Content-Type-Options":"nosniff"}});
export async function audit(env:Env,adminId:string,action:string,targetType:string,targetId:string,reason:string,before:unknown,after:unknown){
 await env.DB.prepare("INSERT INTO admin_audit_logs(id,admin_id,action,target_type,target_id,reason,before_json,after_json) VALUES(?,?,?,?,?,?,?,?)")
 .bind(crypto.randomUUID(),adminId,action,targetType,targetId,reason,JSON.stringify(before??null),JSON.stringify(after??null)).run();
}