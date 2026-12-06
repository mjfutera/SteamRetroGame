import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
root=sys.argv[1]
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(("127.0.0.1",8769),functools.partial(Q,directory=root))
threading.Thread(target=srv.serve_forever,daemon=True).start()
JS="(()=>{const p=document.getElementById('pop');if(+getComputedStyle(p).opacity<.05)return null;const v=[...p.querySelectorAll('img')].filter(i=>i.style.display==='block').map(i=>i.getAttribute('src'));return v.join(',')})()"
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
        pg=await b.new_page(viewport={"width":900,"height":700})
        errs=[];pg.on("pageerror",lambda e:errs.append(str(e)))
        await pg.goto("http://127.0.0.1:8769/index.html");await pg.wait_for_timeout(1500)
        for typ in ["slap","kick","punch","poke","slap","kick"]:
            await pg.click(f"[data-f={typ}]")
            seen=[]
            for i in range(140):
                v=await pg.evaluate(JS)
                if v and (not seen or seen[-1]!=v): seen.append(v)
                await pg.wait_for_timeout(80)
            print(typ,"->",seen)
            await pg.wait_for_timeout(500)
        print("errors:",errs);await b.close()
asyncio.run(main());srv.shutdown()
