(()=>{'use strict';
const w=window,C=w.FinjanVideoCatalog;if(!C)return;const p=new URLSearchParams(location.search),token=p.get('video-token')||'',preview=p.get('finjan-video-preview')==='1'&&parent!==w,home=document.body.dataset.page==='index';
function apply(data){if(home){w.FinjanHomeCatalog=data?C.convert(data):null;w.dispatchEvent(new Event('finjan-home-catalog'));return}w.FinjanVideoCenter?.setCatalog(data);w.finjanRenderVideoCenter?.();w.finjanRenderEpisode?.()}
if(preview){w.addEventListener('message',e=>{if(e.origin!==location.origin||e.source!==parent||e.data?.token!==token||e.data?.type!=='finjan-video-catalog-draft')return;const c=e.data.data;if(c!==null&&C.check(c))return;apply(c)});document.addEventListener('click',e=>{if(e.target.closest?.('a'))e.preventDefault()},true);parent.postMessage({type:'finjan-video-catalog-ready',token},location.origin);return}
(async()=>{for(let i=0;i<100&&!w.FinjanAuth;i++)await new Promise(r=>setTimeout(r,150));const A=w.FinjanAuth;if(!A)return;try{await A.ready;const {data,error}=await A.client.rpc('finjan_video_catalog_public');if(!error&&data)apply(data)}catch{}})();
})();
