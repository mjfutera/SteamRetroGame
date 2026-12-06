import sys, asyncio, functools, http.server, threading
from playwright.async_api import async_playwright
root, out = sys.argv[1], sys.argv[2]
H = functools.partial(http.server.SimpleHTTPRequestHandler, directory=root)
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 8765), H)
threading.Thread(target=srv.serve_forever, daemon=True).start()
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox"])
        pg = await b.new_page(viewport={"width": 1100, "height": 900})
        errs = []
        pg.on("pageerror", lambda e: errs.append(str(e)))
        pg.on("console", lambda m: m.type == "error" and errs.append(m.text))
        await pg.goto("http://127.0.0.1:8765/index.html")
        await pg.wait_for_timeout(2500)
        await pg.screenshot(path=f"{out}/a.png")
        await pg.click("#bones")
        await pg.click("[data-g=both]")
        await pg.wait_for_timeout(600)
        await pg.screenshot(path=f"{out}/b.png")
        await pg.click("#bHoop")
        await pg.click("[data-g=kick]")
        await pg.wait_for_timeout(350)
        await pg.screenshot(path=f"{out}/c.png")
        print("errors:", errs)
        await b.close()
asyncio.run(main())
srv.shutdown()
