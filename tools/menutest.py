import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
root,out=sys.argv[1],sys.argv[2]
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(("127.0.0.1",8771),functools.partial(Q,directory=root))
threading.Thread(target=srv.serve_forever,daemon=True).start()
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
        for vw,vh,tag in((1280,800,'deck'),(390,844,'phone')):
            pg=await b.new_page(viewport={"width":vw,"height":vh})
            errs=[];pg.on("pageerror",lambda e:errs.append(str(e)))
            await pg.goto("http://127.0.0.1:8771/index.html");await pg.wait_for_timeout(1500)
            await pg.screenshot(path=f"{out}/m_{tag}_1.png")
            await pg.click("text=Graj");await pg.wait_for_timeout(700);await pg.screenshot(path=f"{out}/m_{tag}_2.png")
            await pg.click("[data-game=siatkowka]");await pg.wait_for_timeout(500)
            await pg.click('[data-mode="1vAI"]');await pg.wait_for_timeout(400);await pg.screenshot(path=f"{out}/m_{tag}_3.png")
            await pg.click("#start");await pg.wait_for_timeout(500);await pg.screenshot(path=f"{out}/m_{tag}_4.png")
            await pg.keyboard.press("Escape");await pg.keyboard.press("Escape");await pg.keyboard.press("Escape")
            await pg.wait_for_timeout(300);await pg.click("text=Ustawienia");await pg.wait_for_timeout(500);await pg.screenshot(path=f"{out}/m_{tag}_5.png")
            print(tag,"errors:",errs);await pg.close()
        await b.close()
asyncio.run(main());srv.shutdown()
