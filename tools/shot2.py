import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
from PIL import Image
root, out, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
H = functools.partial(http.server.SimpleHTTPRequestHandler, directory=root)
class Q(H.func):
    def log_message(self,*a): pass
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 8766), functools.partial(Q, directory=root))
threading.Thread(target=srv.serve_forever, daemon=True).start()
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox"])
        pg = await b.new_page(viewport={"width": 900, "height": 560})
        errs = []
        pg.on("pageerror", lambda e: errs.append(str(e)))
        await pg.goto("http://127.0.0.1:8766/index.html")
        await pg.wait_for_timeout(1500)
        shots=[]
        for i in range(n):
            el = await pg.query_selector("#stage")
            path=f"{out}/f{i}.png"; await el.screenshot(path=path); shots.append(path)
            await pg.wait_for_timeout(700)
        print("errors:", errs)
        await b.close()
    ims=[Image.open(s) for s in shots]; w,h=ims[0].size; w2,h2=w//2,h//2
    cols=4; rows=(len(ims)+cols-1)//cols
    sheet=Image.new("RGB",(w2*cols,h2*rows),"white")
    for i,im in enumerate(ims): sheet.paste(im.resize((w2,h2)),((i%cols)*w2,(i//cols)*h2))
    sheet.save(f"{out}/sheet.png")
asyncio.run(main())
srv.shutdown()
