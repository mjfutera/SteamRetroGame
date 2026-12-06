import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
root=sys.argv[1]
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(("127.0.0.1",8770),functools.partial(Q,directory=root))
threading.Thread(target=srv.serve_forever,daemon=True).start()
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
        pg=await b.new_page(viewport={"width":900,"height":700})
        errs=[];pg.on("pageerror",lambda e:errs.append(str(e)))
        await pg.goto("http://127.0.0.1:8770/index.html");await pg.wait_for_timeout(1000)
        await pg.click("[data-f=punch]")
        last=None
        for i in range(200):
            v=await pg.evaluate("(()=>{const g=window.__game;return [g.mode,g.stress.Rudy.toFixed(3),g.stress.Kuba.toFixed(3),g.score.Rudy,g.score.Kuba,g.t.toFixed(2)]})()")
            k=tuple(v[:5])
            if k!=last: print(i,v); last=k
            await pg.wait_for_timeout(100)
        print("errors",errs);await b.close()
asyncio.run(main());srv.shutdown()
