import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
root,out=sys.argv[1],sys.argv[2]
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(("127.0.0.1",8772),functools.partial(Q,directory=root))
threading.Thread(target=srv.serve_forever,daemon=True).start()
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
        ctx=await b.new_context(viewport={"width":390,"height":700},has_touch=True,is_mobile=True)
        pg=await ctx.new_page();errs=[];pg.on("pageerror",lambda e:errs.append(str(e)))
        await pg.goto("http://127.0.0.1:8772/index.html");await pg.wait_for_timeout(1200)
        await pg.click("text=Graj");await pg.wait_for_timeout(500)
        await pg.click("[data-game=siatkowka]");await pg.wait_for_timeout(500)
        await pg.click('[data-mode="1vAI"]');await pg.wait_for_timeout(400)
        info=await pg.evaluate("(()=>{const s=document.querySelector('#s-mode');return [s.scrollHeight,s.clientHeight]})()")
        await pg.evaluate("document.querySelector('#s-mode').scrollTop=9999");await pg.wait_for_timeout(300)
        await pg.screenshot(path=f"{out}/scroll.png")
        vis=await pg.evaluate("(()=>{const r=document.querySelector('#start').getBoundingClientRect();return [Math.round(r.top),Math.round(r.bottom),innerHeight]})()")
        print("scrollH/clientH",info,"start btn",vis,"errors",errs);await b.close()
asyncio.run(main());srv.shutdown()
