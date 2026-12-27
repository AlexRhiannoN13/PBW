"""Smoke test against a local Web export. Run with Python and Playwright."""
import functools
import http.server
import pathlib
import sys
import threading
from playwright.sync_api import sync_playwright

root = pathlib.Path(sys.argv[1]).resolve()
out = pathlib.Path(sys.argv[2]).resolve()
out.mkdir(parents=True, exist_ok=True)
handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(root))
with http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler) as httpd, sync_playwright() as pw:
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    browser = pw.chromium.launch(executable_path="/usr/bin/chromium", args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader"])
    page = browser.new_page(viewport={"width": 390, "height": 844}, has_touch=True)
    page.on("console", lambda m: print(m.type, m.text[:260], flush=True))
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto(f"http://127.0.0.1:{httpd.server_port}/",timeout=60000)
    page.locator("#status").wait_for(state="hidden", timeout=120000)
    page.wait_for_timeout(11000)
    page.screenshot(path=out/"inicio.png",timeout=60000)
    page.touchscreen.tap(101, 385)
    page.wait_for_timeout(5500)
    page.screenshot(path=out/"vertical.png",timeout=60000)
    page.set_viewport_size({"width": 844, "height": 390})
    page.wait_for_timeout(5000)
    page.screenshot(path=out/"horizontal.png",timeout=60000)
    assert not errors, errors
    browser.close()
    httpd.shutdown()
