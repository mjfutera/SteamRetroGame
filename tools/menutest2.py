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
        pg=await b.new_page(viewport={"width":1280,"height":800})
        errs=[];pg.on("pageerror",lambda e:errs.append(str(e)))
        await pg.goto("http://127.0.0.1:8772/index.html");await pg.wait_for_timeout(1500)
        await pg.click("text=Graj");await pg.wait_for_timeout(700)
        await pg.mouse.wheel(0,2000);await pg.wait_for_timeout(500)
        await pg.screenshot(path=f"{out}/g_all.png")
        await pg.click("[data-cat=Planszowe]");await pg.wait_for_timeout(500)
        await pg.screenshot(path=f"{out}/g_plansz.png")
        print("errors:",errs);await b.close()
asyncio.run(main());srv.shutdown()
