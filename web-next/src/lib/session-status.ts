// Workflow status is authoritative; a leftover status branch must never revive a stopped run.
export type SessionStats={ram_total_gb?:number;ram_used_gb?:number;ram_free_gb?:number;disk_total_gb?:number;disk_free_gb?:number;cpu_percent?:number;uptime_menit?:number;updated_at?:string};
export type SessionFile={run_id?:string|number;run_attempt?:string|number;active?:boolean;started_at?:string;expires_at?:string;heartbeat_at?:string;rdp_user?:string;hostname?:string;hardware?:{cpu_threads?:number;ram_gb?:number;disk_free_gb?:number};statistik?:SessionStats;games?:Record<string,unknown>;media?:Record<string,unknown>;game_environment?:Record<string,unknown>;akses?:{mode?:string;rustdesk?:{id?:string;status?:string;note?:string};tailscale?:{ip?:string;status?:string;note?:string}}};
export type StatusRun={id:number;status:string;conclusion:string|null;run_attempt?:number};
export type JobStep={name:string;status:string;conclusion:string|null;number:number};
export type StatusJob={id:number;name:string;status:string;conclusion:string|null;steps?:JobStep[]};
const pending=["queued","waiting","requested","pending"];
const optionalStepRe=/^(Pulihkan sesi sebelumnya|Verifikasi dependensi|Toolkit grafis opsional|Setup grafis|Setup tampilan|Storage boost|Simpan sesi|Upload simpanan sesi|Finalize)/i;
export function sessionState(run:StatusRun|null,session:SessionFile|null,jobs:StatusJob[]=[],now=Date.now()){
 const running=run?.status==="in_progress",active=!!run&&(running||pending.includes(run.status));
 const matching=!!run&&String(session?.run_id)===String(run.id)&&(Number(session?.run_attempt||1)===Number(run.run_attempt||1));
 const steps=jobs.flatMap(j=>j.steps||[]).map(s=>({name:s.name,status:s.status,conclusion:s.conclusion,number:s.number}));
 const fatalFailure=steps.find((s,idx)=>{
  if(s.conclusion!=="failure"&&s.conclusion!=="timed_out")return false;
  if(optionalStepRe.test(s.name))return false;
  // If a later non-cleanup step is running or completed, this step had continue-on-error: true
  const laterActive=steps.slice(idx+1).some(nxt=>(nxt.status==="in_progress"||nxt.conclusion==="success")&&!/^(Simpan sesi|Upload simpanan|Finalize|Post )/i.test(nxt.name));
  return !laterActive;
 })||null;
 const current=!!(running&&matching&&session?.active&&Date.parse(session.expires_at||"")>now&&!fatalFailure);
 const rd=current?session?.akses?.rustdesk:null;
 // 1.2.0: RustDesk only. Advertise numeric ID when ready.
 const host=rd?.status==="ok"&&rd?.id&&/^\d{9,10}$/.test(rd.id)?rd.id:null;
 const phase=run?.status==="completed"?(run.conclusion==="success"?"stopped":run.conclusion==="cancelled"?"cancelled":"failed"):fatalFailure?"failed":pending.includes(run?.status||"")?"queued":current&&host?"ready":active?"preparing":"stopped";
 return {active,current,phase,connection:host?{host,port:0,username:session?.rdp_user||"xyadmin",password_required:true,transport:"rustdesk",rustdesk_id:host}:null,progress:{current_step:steps.find(s=>s.status==="in_progress")?.name||null,failed_step:fatalFailure?.name||null,completed:steps.filter(s=>s.status==="completed").length,total:steps.length,steps}};
}
