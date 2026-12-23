const {SUPABASE_URL,SERVICE_KEY,SLACK_WEBHOOK}=process.env;
const day=n=>new Date(Date.now()+n*864e5).toLocaleDateString('en-CA',{timeZone:'Asia/Kolkata'});
const res=await fetch(`${SUPABASE_URL}/rest/v1/posts?status=neq.Live&order=due`,{headers:{apikey:SERVICE_KEY}});
if(!res.ok)throw new Error(await res.text());
const lines=(await res.json()).flatMap(p=>{
  const ok=p.status==='Approved';
  const tag=p.go_live<day(0)||(!ok&&p.due<day(0))?'LATE':!ok&&p.due<=day(1)?'Due soon':ok&&p.go_live<=day(1)?'Publish':null;
  const who=p.status==='Client review'?`client (${p.owner} to follow up)`:p.owner;
  return tag?[`${tag}: ${p.title} [${p.status}], due ${p.due}, go-live ${p.go_live}, waiting on ${who}`]:[];
});
if(lines.length){
  const r=await fetch(SLACK_WEBHOOK,{method:'POST',body:JSON.stringify({text:`Today’s posts needing action\n${lines.join('\n')}`})});
  if(!r.ok)throw new Error('Slack failed: '+r.status);
}
console.log(`${lines.length} reminders`);
