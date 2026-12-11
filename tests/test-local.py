from playwright.sync_api import sync_playwright
import base64, pathlib, io,zipfile
root=pathlib.Path(__file__).resolve().parents[1]
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox'])
 page=browser.new_page(viewport={'width':390,'height':844}); errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 def load(rel):
  html=(root/rel).read_text().replace('<link rel="stylesheet" href="../css/finjan-contact.css">','<style>'+ (root/'css/finjan-contact.css').read_text()+'</style>').replace('<script src="../js/finjan-contact.js"></script>','<script>if(!crypto.randomUUID)crypto.randomUUID=()=>Math.random().toString(36).slice(2);</script><script>'+ (root/'js/finjan-contact.js').read_text()+'</script>');page.set_content(html)
 load('tests/attachment-mock.html');page.locator('#fc-file-input').wait_for(state='attached');
 png=base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aH1sAAAAASUVORK5CYII=')
 inp=page.locator('#fc-file-input'); inp.set_input_files([{'name':'photo.png','mimeType':'image/png','buffer':png},{'name':'wrong.png','mimeType':'image/png','buffer':b'not png'},{'name':'bad.exe','mimeType':'application/octet-stream','buffer':b'MZ'}]);page.wait_for_function("document.querySelectorAll('.fc-attach-item').length===1 && document.querySelector('.fc-attach-status').textContent.includes('bad.exe')")
 # DOCX structure and removal
 b=io.BytesIO();
 with zipfile.ZipFile(b,'w') as z:z.writestr('[Content_Types].xml','<Types/>');z.writestr('word/document.xml','<document/>')
 inp.set_input_files({'name':'sample.docx','mimeType':'application/vnd.openxmlformats-officedocument.wordprocessingml.document','buffer':b.getvalue()});page.wait_for_function("document.querySelectorAll('.fc-attach-item').length===2");page.locator('.fc-remove').last.click();assert page.locator('.fc-attach-item').count()==1
 # oversized and count cap
 inp.set_input_files({'name':'large.pdf','mimeType':'application/pdf','buffer':b'%PDF-'+b'x'*10485760});page.wait_for_function("document.querySelector('.fc-attach-status').textContent.includes('large.pdf')");assert page.locator('.fc-attach-item').count()==1
 page.locator('[name=subject]').fill('اختبار');page.locator('[name=message]').fill('رسالة اختبار');page.locator('button[type=submit]').click();page.wait_for_function("document.querySelector('.fc-status').dataset.state==='error'");assert page.locator('[name=message]').input_value()=='رسالة اختبار';assert page.locator('.fc-attach-item').count()==1
 page.locator('button[type=submit]').click();page.wait_for_function("document.querySelector('.fc-status').dataset.state==='success'");assert page.evaluate("calls.filter(x=>x==='upload').length")==1;assert page.locator('.fc-attach-item').count()==0
 assert page.evaluate('document.documentElement.scrollWidth<=innerWidth');assert not errors,errors
 page=browser.new_page();load('preview/contact.html');page.get_by_text('حكايتك تبدأ برسالة').wait_for();assert page.locator('#fc-file-input').count()==0
 print('PASS: guest gate, valid PNG and DOCX, malformed PNG and executable rejection, size cap, removal, mocked upload and failed finalization retry without reupload, mobile width; no JS page errors.')
 browser.close()
