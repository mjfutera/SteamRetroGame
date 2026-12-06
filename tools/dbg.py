import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
root=sys.argv[1]
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(("127.0.0.1",8767),functools.partial(Q,directory=root))
threading.Thread(target=srv.serve_forever,daemon=True).start()
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
        pg=await b.new_page(viewport={"width":900,"height":560})
        await pg.goto("http://127.0.0.1:8767/index.html")
        for i in range(120):
            r=await pg.evaluate("(()=>{const e=document.getElementById('pop');const r=e.getBoundingClientRect();return [getComputedStyle(e).opacity,Math.round(r.left),Math.round(r.width),e.style.transform]})()")
            if float(r[0])>0: print(i,r)
            await pg.wait_for_timeout(150)
        await b.close()
asyncio.run(main()); srv.shutdown()
