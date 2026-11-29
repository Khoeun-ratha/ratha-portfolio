// Screenshot a live site for scripts/make_showcase.py, with real phone
// emulation (headless Chrome's --window-size can't go below ~500 px).
//
// 1. Start Chrome:  chrome --headless=new --remote-debugging-port=9333
//                   --user-data-dir=<temp dir> about:blank
// 2. Desktop:  node scripts/screenshot.mjs <url> desk.png 1440 850 2 0 6000
//    Phone:    node scripts/screenshot.mjs <url> phone.png 390 783 3 1 8000
//    (sizes match the browser / phone screens in make_showcase.py)
//
// Args: <url> <out.png> <width> <height> <scale> <mobile 0|1> <waitMs> [scrollY]
const [url, out, w, h, scale, mobile, wait, scrollY = '0'] = process.argv.slice(2);
import { writeFileSync } from 'node:fs';

const targets = await (await fetch('http://127.0.0.1:9333/json/new?about:blank', { method: 'PUT' })).json();
const ws = new WebSocket(targets.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener('open', r, { once: true }));
let id = 0;
const pending = new Map();
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data);
  if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
});
const send = (method, params = {}) => new Promise((r) => {
  const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params }));
});
const isMobile = mobile === '1';
await send('Emulation.setDeviceMetricsOverride', {
  width: +w, height: +h, deviceScaleFactor: +scale, mobile: isMobile,
});
if (isMobile) {
  await send('Emulation.setUserAgentOverride', {
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
  });
  await send('Emulation.setTouchEmulationEnabled', { enabled: true });
}
await send('Page.enable');
await send('Page.navigate', { url });
await new Promise((r) => setTimeout(r, +wait));
if (+scrollY) {
  await send('Runtime.evaluate', { expression: `window.scrollTo(0, ${+scrollY})` });
  await new Promise((r) => setTimeout(r, 1500));
}
const shot = await send('Page.captureScreenshot', { format: 'png' });
writeFileSync(out, Buffer.from(shot.result.data, 'base64'));
console.log('saved', out);
ws.close();
