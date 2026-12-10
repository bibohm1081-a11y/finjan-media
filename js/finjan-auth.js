/* FINJAN Auth: Supabase public client; never place a secret key in this file. */
(()=>{'use strict';
 const d=document,w=window, ar=()=>d.documentElement.lang!=='en',t=(a,b)=>ar()?a:b;
 const URL_BASE='https://jgrxqjprjtsyonmfgsbh.supabase.co';
 const PUBLIC_KEY='sb_publishable_U_qp7xPKRJoubQsG1QAX9A_FL9pyf--';
 const REDIRECT='https://bibohm1081-a11y.github.io/finjan-media/index.html';
 let client=null,session=null,initialized=false,recovery=false,failed=false;
 const previewKey='finjan-auth-preview-return';
 const el=(tag,txt)=>{const n=d.createElement(tag);if(txt!==undefined)n.textContent=txt;return n};
 const button=(txt,fn)=>{const b=el('button',txt);b.type='button';b.className='save';b.onclick=fn;return b};
 const profile=()=>d.querySelector('site-header .profile-toggle');
 const panel=()=>d.querySelector('site-header #profile-panel');
 const originalIcon=profile()?.innerHTML||'';
 const openProfile=()=>{const b=profile();if(b&&b.getAttribute('aria-expanded')!=='true')b.click()};
 const loadLibrary=()=>new Promise((resolve,reject)=>{
   if(w.supabase?.createClient)return resolve();
   const s=el('script');s.src='https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2';s.async=true;
   const timer=setTimeout(()=>{s.remove();reject(new Error('Auth library timeout'))},12000);
   s.onload=()=>{clearTimeout(timer);w.supabase?.createClient?resolve():reject(new Error('Auth library unavailable'))};
   s.onerror=()=>{clearTimeout(timer);reject(new Error('Auth library unavailable'))};d.head.append(s);
 });
 function avatar(node,user){if(!node)return;node.replaceChildren();if(!user){node.innerHTML=originalIcon;return}
   const meta=user.user_metadata||{},name=String(meta.finjan_name||meta.full_name||meta.name||user.email||'?');
   const fallback=()=>{const a=el('span',Array.from(name.trim())[0]?.toUpperCase()||'?');a.style.cssText='font-weight:700;font-size:1.05em;display:grid;place-items:center;width:100%;height:100%';node.replaceChildren(a)};
   if(meta.finjan_avatar_hidden)return fallback();
   try{const u=new URL(meta.avatar_url||meta.picture||'');if(u.protocol!=='https:'||!(u.hostname==='googleusercontent.com'||u.hostname.endsWith('.googleusercontent.com')))return fallback();
     const img=el('img');img.alt='';img.referrerPolicy='no-referrer';img.style.cssText='width:100%;height:100%;object-fit:cover;border-radius:50%;display:block';img.onerror=fallback;img.src=u.href;node.append(img);
   }catch{fallback()}
 }
 function markPreview(){try{if(new URLSearchParams(location.search).get('aiPreview')==='1')sessionStorage.setItem(previewKey,'1')}catch{}}
 function restorePreview(){try{if(sessionStorage.getItem(previewKey)==='1'&&session){sessionStorage.removeItem(previewKey);const u=new URL(location.href);u.searchParams.set('aiPreview','1');history.replaceState(history.state,'',u.href)}}catch{}}
 function render(){if(w.FinjanHub?.renderMenu&&!recovery){w.FinjanHub.renderMenu(session?.user||null,failed);return}const p=panel(),b=profile();if(!p||!b)return;const f=p.querySelector('.profile-form'),user=session?.user||null;if(!f)return;
   avatar(b,user);avatar(p.querySelector('.avatar'),user);b.setAttribute('aria-label',user?t('حسابي','My account'):t('تسجيل الدخول','Sign in'));
   p.querySelector('.profile-name').textContent=user?String(user.user_metadata?.finjan_name||user.user_metadata?.full_name||user.user_metadata?.name||user.email||'FINJAN'):t('زائر','Guest');
   p.querySelector('.profile-summary .panel-note').textContent=user?(user.email||''):t('حساب موحد لموقع فنجان','One account for Finjan Media');
   f.replaceChildren();f.onsubmit=e=>e.preventDefault();const status=el('p');status.className='panel-note profile-status';status.setAttribute('role','status');
   if(failed){status.textContent=t('تعذر تحميل تسجيل الدخول. أعد تحميل الصفحة.','Sign-in unavailable. Reload the page.');f.append(status);return}
   if(!client){status.textContent=t('جارٍ تجهيز الحساب…','Loading account…');f.append(status);return}
   const run=async(fn)=>{const controls=[...f.querySelectorAll('button,input')];controls.forEach(x=>x.disabled=true);status.textContent=t('جارٍ التنفيذ…','Working…');try{await fn()}catch(e){status.textContent=t('تعذر إكمال العملية: ','Unable to complete: ')+(e?.message||'Error')}finally{controls.forEach(x=>x.disabled=false)}};
   const field=(label,type,auto)=>{const l=el('label',label),i=el('input');i.type=type;i.autocomplete=auto;i.required=true;l.append(i);f.append(l);return i};
   if(recovery&&user){const pw=field(t('كلمة المرور الجديدة','New password'),'password','new-password');pw.minLength=8;f.append(button(t('حفظ كلمة المرور','Save password'),()=>run(async()=>{if(!pw.reportValidity())return;const {error}=await client.auth.updateUser({password:pw.value});if(error)throw error;recovery=false;render()})),status);return}
   if(user){f.append(button(t('محادثاتي في اسأل فنجان','My Finjan conversations'),()=>{if(w.FinjanAIPreview?.open){b.click();w.FinjanAIPreview.open()}}),button(t('تسجيل الخروج','Sign out'),()=>run(async()=>{const {error}=await client.auth.signOut({scope:'local'});if(error)throw error})),status);return}
   f.append(button(t('الدخول باستخدام Google','Continue with Google'),()=>run(async()=>{markPreview();const {error}=await client.auth.signInWithOAuth({provider:'google',options:{redirectTo:REDIRECT}});if(error)throw error})));
   const email=field(t('البريد الإلكتروني','Email'),'email','email'),pw=field(t('كلمة المرور','Password'),'password','current-password');pw.minLength=8;
   const login=()=>run(async()=>{if(!email.reportValidity()||!pw.reportValidity())return;const {error}=await client.auth.signInWithPassword({email:email.value.trim(),password:pw.value});if(error)throw error});
   f.onsubmit=e=>{e.preventDefault();login()};const loginButton=button(t('تسجيل الدخول','Sign in'),login);loginButton.type='submit';loginButton.onclick=null;
   f.append(loginButton,button(t('إنشاء حساب','Create account'),()=>run(async()=>{if(!email.reportValidity()||!pw.reportValidity())return;markPreview();const {data,error}=await client.auth.signUp({email:email.value.trim(),password:pw.value,options:{emailRedirectTo:REDIRECT}});if(error)throw error;status.textContent=data.session?t('تم الدخول','Signed in'):t('راجع بريدك لتأكيد الحساب.','Check your email to confirm the account.')})),button(t('نسيت كلمة المرور؟','Forgot password?'),()=>run(async()=>{if(!email.reportValidity())return;markPreview();const {error}=await client.auth.resetPasswordForEmail(email.value.trim(),{redirectTo:REDIRECT});if(error)throw error;status.textContent=t('إذا كان البريد مسجلًا، ستصلك رسالة استعادة.','If the email is registered, a reset message will arrive.')})),status);
 }
 async function initialize(){try{await loadLibrary();client=w.supabase.createClient(URL_BASE,PUBLIC_KEY,{auth:{flowType:'pkce',persistSession:true,autoRefreshToken:true,detectSessionInUrl:true,storageKey:'finjan-media-auth-v1'}});
   client.auth.onAuthStateChange((event,next)=>{const wasInitialized=initialized;const old=session?.user?.id||null;session=next; if(event==='PASSWORD_RECOVERY')recovery=true;const changed=old!==(next?.user?.id||null);setTimeout(()=>{restorePreview();render();if(recovery)openProfile();if(wasInitialized&&event!=='INITIAL_SESSION'&&changed&&!recovery){const ai=d.getElementById('fai-panel');if(ai){ai.hidden=true;ai.replaceChildren()}location.reload()}},0)});
   const {data,error}=await client.auth.getSession();if(error)throw error;session=data.session;restorePreview();initialized=true;render();if(recovery)openProfile();
 }catch{failed=true;initialized=true;render()}}
 const unwrap=async(p)=>{const {data,error}=await p;if(error)throw error;return data};
 const requireClient=()=>{if(!client||failed)throw Error(t('المصادقة غير متاحة','Authentication unavailable'));return client};
 w.FinjanAuth={get recovery(){return recovery},get client(){return requireClient()},async login(email,password){return unwrap(requireClient().auth.signInWithPassword({email,password}))},async signup(name,email,password){markPreview();return unwrap(requireClient().auth.signUp({email,password,options:{emailRedirectTo:REDIRECT,data:{finjan_name:name}}}))},async google(){markPreview();return unwrap(requireClient().auth.signInWithOAuth({provider:'google',options:{redirectTo:REDIRECT}}))},async reset(email){return unwrap(requireClient().auth.resetPasswordForEmail(email,{redirectTo:REDIRECT}))},async update(attrs){const data=await unwrap(requireClient().auth.updateUser(attrs));if(data?.user&&session)session={...session,user:data.user};render();return data},async finishRecovery(password){await unwrap(requireClient().auth.updateUser({password}));recovery=false;render()},async logout(scope='local'){return unwrap(requireClient().auth.signOut({scope}))},get user(){return session?.user||null},get available(){return !!client&&!failed},open:openProfile,async token(expectedId){if(!client)throw new Error('Sign in required');const {data,error}=await client.auth.getSession();if(error||!data.session||data.session.user.id!==expectedId)throw new Error('Sign in required');return data.session.access_token}};
 render();w.FinjanAuth.ready=initialize();
})();
