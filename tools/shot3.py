import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
from PIL import Image
root,out,btn,n,gap=sys.argv[1],sys.argv[2],sys.argv[3],int(sys.argv[4]),int(sys.argv[5])
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(("127.0.0.1",8768),functools.partial(Q,directory=root))
threading.Thread(target=srv.serve_forever,daemon=True).start()
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
        pg=await b.new_page(viewport={"width":900,"height":700})
        errs=[];pg.on("pageerror",lambda e:errs.append(str(e)))
        await pg.goto("http://127.0.0.1:8768/index.html");await pg.wait_for_timeout(1200)
        await pg.click(btn)
        shots=[]
        for i in range(n):
            el=await pg.query_selector("#stage");pth=f"{out}/p{i}.png";await el.screenshot(path=pth);shots.append(pth)
            await pg.wait_for_timeout(gap)
        print("errors:",errs);await b.close()
    ims=[Image.open(s) for s in shots];w,h=ims[0].size;w2,h2=w//2,h//2;cols=4;rows=(len(ims)+3)//4
    sh=Image.new("RGB",(w2*cols,h2*rows),"white")
    for i,im in enumerate(ims): sh.paste(im.resize((w2,h2)),((i%cols)*w2,(i//cols)*h2))
    sh.save(f"{out}/psheet.png")
asyncio.run(main());srv.shutdown()
