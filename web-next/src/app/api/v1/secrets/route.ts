import {NextRequest} from "next/server";
import {context,guarded,reply,origin,body,gh,ApiError} from "@/lib/api";
import {db} from "@/lib/db";
import {githubSealedBox,sealPassword} from "@/lib/vault";
export async function POST(req:NextRequest){return guarded(async()=>{
 const c=await context(req,true);origin(req);const data=await body(req);
 const password=typeof data.password==="string"?data.password:"";
 const rustdesk=typeof data.rustdesk==="string"?data.rustdesk.trim():(typeof data.tailscale==="string"?data.tailscale.trim():"");
 if(!password&&!rustdesk)throw new ApiError(400,"Isi minimal satu secret untuk disimpan");
 if(password&&(password.length<12||password.length>128||/[\x00-\x1f]/.test(password)||[/[a-z]/,/[A-Z]/,/[0-9]/,/[^a-zA-Z0-9]/].filter(r=>r.test(password)).length<3))throw new ApiError(400,"Password RDP minimal 12 karakter, maksimal 128, dengan minimal 3 jenis: huruf kecil, huruf besar, angka, simbol");
 if(rustdesk&&(rustdesk.length<6||rustdesk.length>128||/[\x00-\x1f]/.test(rustdesk)))throw new ApiError(400,"RustDesk password minimal 6 karakter, maksimal 128");
 const r=await gh<{permissions?:{push?:boolean}}>(c,"");if(!c.installationId&&!r.permissions?.push)throw new ApiError(403,"Akses tulis repository diperlukan");
 const publicKey=await gh<{key:string;key_id:string}>(c,"/actions/secrets/public-key");const saved:string[]=[];
 // Store secrets. Blanks leave existing secrets unchanged.
 for(const [name,value] of [["RUSTDESK_PASSWORD",rustdesk],["RDP_PASSWORD",password]])if(value){
  await gh(c,"/actions/secrets/"+name,"PUT",{encrypted_value:githubSealedBox(publicKey.key,value),key_id:publicKey.key_id});saved.push(name);
  if(name==="RDP_PASSWORD"){
   await db().prepare("DELETE FROM credentials WHERE repo=?").bind(c.repo).run();
   if(data.remember===true){const metadata=await gh<{updated_at:string}>(c,"/actions/secrets/RDP_PASSWORD");await db().prepare("INSERT INTO credentials(repo,payload,remote_updated,updated) VALUES(?,?,?,?)").bind(c.repo,sealPassword(c.repo,password),metadata.updated_at,Date.now()).run();}
  }
 }
 return reply({ok:true,saved,password_stored:!!password&&data.remember===true});
})}
