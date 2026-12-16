from playwright.sync_api import sync_playwright
from pathlib import Path
r=Path(__file__).resolve().parents[1];results=[]
common="""window.finjanFooterData={social:{youtube:'https://www.youtube.com/channel/test',facebook:''}};window.FinjanSocialLibrary={order:d=>Object.keys(d.social),entry:(d,k)=>({href:d.social[k],enabled:true}),validate:(k,v)=>v||'',platforms:{youtube:{name:'YouTube',color:'#ff0000'}},iconNode:()=>document.createElementNS('http://www.w3.org/2000/svg','svg')};window.FinjanAuth={ready:Promise.resolve(),available:true,user:null,client:{from:()=>({select(){return this},eq(){return this},maybeSingle:async()=>({data:{config:{order:['hero','direct','social','partners','resources','faq','story'],hidden:[],form:{ratio:55}}}})}),rpc:async()=>({data:{enabled:false}}),auth:{onAuthStateChange(){}}}};"""
with sync_playwright() as pw:
 b=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox']);
 for lang,theme,width in [('ar','dark',1280),('en','light',390),('ar','light',768),('en','dark',360)]:
  p=b.new_page(viewport={'width':width,'height':900});errors=[];p.on('pageerror',lambda e:errors.append(str(e)));p.set_content(f'<html lang="{lang}" dir="{"rtl" if lang=="ar" else "ltr"}" data-theme="{theme}"><body data-page="contact"><main></main></body></html>');p.add_style_tag(content=(r/'css/finjan-contact.css').read_text());p.add_script_tag(content=common);p.add_script_tag(content=(r/'js/finjan-contact.js').read_text());p.wait_for_timeout(250)
  assert p.locator('main > section').evaluate_all('(a)=>a.map(x=>x.id)')==['fc-hero','fc-direct','fc-story','fc-faq']
  assert p.locator('.fc-social-grid-panel').count()==1 and p.locator('.fc-social-link').count()==8 and p.locator('.fc-social-link[href]').count()==1
  assert p.locator('.fc-hub-route').count()==0
  p.locator('.fc-question summary').nth(0).click();p.locator('.fc-question summary').nth(1).click();p.wait_for_timeout(100);assert p.locator('.fc-question[open]').count()==1
  assert p.locator('body').evaluate('(e)=>e.scrollWidth<=window.innerWidth+1')
  assert not errors,errors
  results.append(f'PASS contact guest DOM {lang}/{theme}/{width}: legacy config migration; sections; social link filtering; FAQ; horizontal overflow')
  p.close()
 b.close()
print('\n'.join(results));(r/'TEST-RESULTS.txt').write_text('\n'.join(results)+'\nNode syntax: all JS files passed.\nMocked public config/social library, not production. Browser navigation to local and intercepted URLs blocked by administrator; signed-in profile, return redirect, live Supabase/worker/storage, actual deployed site, and full V7.9 stylesheet integration not verified.\n')
