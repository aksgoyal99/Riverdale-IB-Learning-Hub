# Builds web/index.html (Supabase login version) from index.html (artifact version).
import sys,os
src=os.path.join(os.path.dirname(__file__),'index.html');dst=os.path.join(os.path.dirname(__file__),'web','index.html')
s=open(src).read()
def rep(a,b):
    global s
    assert s.count(a)==1,a[:70]
    s=s.replace(a,b)
rep('<div class="who">\n      Viewing as\n      <select id="role" aria-label="Viewing as"></select>\n    </div>','<div class="who"><div id="me"></div><select id="role" aria-label="Viewing as" hidden></select><button class="ghost sm" id="logout" style="margin-top:8px;color:#e6f4f9;border-color:#1d4a5c">Sign out</button></div>')
rep('<dialog id="dlg">','''<div id="login" style="position:fixed;inset:0;background:var(--bg);display:grid;place-items:center;z-index:20;padding:16px"><form id="lform" class="card" style="width:min(420px,100%)"><h1 style="font-size:30px">Riverdale<br>Learning Hub<span style="color:var(--acc)">.</span></h1><p class="mute">Sign in with the email and password the school gave you.</p><label for="lemail">Email</label><input id="lemail" type="email" autocomplete="username" required><label for="lpass">Password</label><input id="lpass" type="password" autocomplete="current-password" required><div class="row" style="margin-top:16px"><button class="acc" type="submit">Sign in</button><span id="lerr" class="mute" style="color:var(--bad)"></span></div></form></div>
<dialog id="dlg">''')
rep('<script>\n{\n/* ---------- helpers','<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.4/dist/umd/supabase.min.js"></script>\n<script src="config.js"></script>\n<script>\n{\n/* ---------- helpers')
rep(" if(db&&mode==='live'){try{await db.collection(c).doc(o.id).set(JSON.parse(JSON.stringify(o)))}catch(e){toast(e?.code==='invalid_argument'?'You can view but not change this data.':'Could not save: '+(e?.code||'error'))}}\n else toast('Saved for this session only (sample mode)');",
 " const {error}=await sb.from('hub_docs').upsert({coll:c,id:o.id,data:JSON.parse(JSON.stringify(o))});if(error)toast(/row-level|policy/i.test(error.message)?'You do not have permission to change this.':'Could not save: '+error.message);")
rep(" if(db&&mode==='live'){try{await db.collection(c).doc(id).delete()}catch(e){toast('Could not delete: '+(e?.code||'error'))}}"," const {error}=await sb.from('hub_docs').delete().eq('coll',c).eq('id',id);if(error)toast('Could not delete: '+error.message);")
rep(" const roleSel=$('role');"," $('me').innerHTML='<b style=\"color:#fff\">'+E(ME.name)+'</b><br>'+E({admin:'Administrator',teacher:'Teacher',student:'Student',parent:'Parent'}[ME.role]||'')+(ME.role==='parent'&&byId('students',V.studentId)?' of '+E(sname(byId('students',V.studentId))):'');\n const roleSel=$('role');")
rep(" const banner=mode==='sample'?"," const banner=mode==='test'?'<div class=\"banner\">Test version for feedback. All students and records here are made up.</div>':mode==='sample'?")
# data loading
i=s.index('/* ---------- data loading ---------- */');j=s.index('}\n</script>\n</body>')
s=s[:i]+'''/* ---------- data loading (Supabase) ---------- */
const C=window.HUB_CONFIG||{};const sb=window.supabase.createClient(C.url,C.key);let ME={};
async function loadAll(){
 COLLS.forEach(c=>S[c]=[]);let from=0;
 for(;;){const {data,error}=await sb.from('hub_docs').select('coll,id,data').range(from,from+999);if(error){toast('Could not load: '+error.message);break}
  data.forEach(r=>{if(S[r.coll])S[r.coll].push({...r.data,id:r.id})});if(data.length<1000)break;from+=1000}
}
async function start(session){
 if(!session){$('login').style.display='grid';return}
 const {data:p,error}=await sb.from('hub_profiles').select('*').eq('user_id',session.user.id).maybeSingle();
 if(error||!p){$('lerr').textContent='This account has no access to the Learning Hub.';await sb.auth.signOut();$('login').style.display='grid';return}
 ME={role:p.role,name:p.display_name,studentId:p.student_id||''};
 Object.assign(V,{role:p.role,studentId:p.student_id||''});
 $('login').style.display='none';$('main').innerHTML='<p class="mute">Loading the school…</p>';
 await loadAll();mode='test';render();
 sb.channel('hub').on('postgres_changes',{event:'*',schema:'public',table:'hub_docs'},pl=>{
  const r=pl.new&&pl.new.coll?pl.new:pl.old;if(!r||!S[r.coll])return;
  S[r.coll]=S[r.coll].filter(x=>x.id!==r.id);if(pl.eventType!=='DELETE')S[r.coll].push({...pl.new.data,id:pl.new.id});
  render.fromData=true;render()}).subscribe();
}
$('lform').addEventListener('submit',async e=>{e.preventDefault();$('lerr').textContent='Signing in…';
 const {data,error}=await sb.auth.signInWithPassword({email:$('lemail').value.trim(),password:$('lpass').value});
 if(error){$('lerr').textContent='Wrong email or password.';return}$('lerr').textContent='';start(data.session)});
$('logout').addEventListener('click',async()=>{await sb.auth.signOut();location.reload()});
sb.auth.getSession().then(({data})=>start(data.session));
'''+s[j:]
os.makedirs(os.path.dirname(dst),exist_ok=True);open(dst,'w').write(s);print('built',dst)
