/**
 * 自动演示录屏：通过 Chrome DevTools Protocol 驱动 Edge（headless），
 * 走一遍「前台浏览 → 加购 → 下单 → 后台登录 → 增删改查 → 出入库 → 订单」，
 * 每一步截一张图，最后由 ffmpeg 合成 MP4。
 *
 * 前置：Edge 以 --remote-debugging-port=9222 启动，Tomcat 已部署 /pdl
 * 运行：node tools/record-demo.mjs [baseUrl]
 */
import fs from 'node:fs';
import path from 'node:path';

const BASE = process.argv[2] || 'http://127.0.0.1:8080/pdl';
const OUT = path.resolve('shots/demo-frames');
const PORT = 9222;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

fs.mkdirSync(OUT, { recursive: true });

/* ---------- 连接 CDP ---------- */
const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
const page = list.find((t) => t.type === 'page');
if (!page) throw new Error('没有找到可用的页面，请确认 Edge 已用 --remote-debugging-port 启动');

const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((res, rej) => {
  ws.onopen = res;
  ws.onerror = rej;
});
let seq = 0;
const pending = new Map();
ws.onmessage = (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.id && pending.has(msg.id)) {
    pending.get(msg.id)(msg);
    pending.delete(msg.id);
  }
};
function send(method, params = {}) {
  return new Promise((res) => {
    const id = ++seq;
    pending.set(id, res);
    ws.send(JSON.stringify({ id, method, params }));
  });
}

await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 1440, height: 880, deviceScaleFactor: 1, mobile: false,
});

let n = 0;
async function shot(label) {
  n += 1;
  const { result } = await send('Page.captureScreenshot', { format: 'jpeg', quality: 88 });
  const file = path.join(OUT, String(n).padStart(2, '0') + '-' + label + '.jpg');
  fs.writeFileSync(file, Buffer.from(result.data, 'base64'));
  console.log('  shot', path.basename(file));
}

async function go(url, wait = 900) {
  await send('Page.navigate', { url });
  await sleep(wait);
}

async function evalJs(expr) {
  return send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true });
}

/* 鼠标移动到元素上方并高亮，让画面更像"真人操作" */
async function hover(sel) {
  await evalJs(`(function(){
    var el = document.querySelector(${JSON.stringify(sel)});
    if (!el) return false;
    el.scrollIntoView({block:'center', behavior:'instant'});
    var r = el.getBoundingClientRect();
    var s = document.createElement('div');
    s.id = '__cursor';
    s.style.cssText = 'position:fixed;z-index:99999;width:26px;height:26px;border-radius:50%;' +
      'border:2px solid #ff6b2c;background:rgba(255,107,44,.25);pointer-events:none;' +
      'left:'+(r.left+r.width/2-13)+'px;top:'+(r.top+r.height/2-13)+'px;transition:all .3s;';
    document.body.appendChild(s);
    return true;
  })()`);
  await sleep(450);
}

async function click(sel) {
  await evalJs(`(function(){var el=document.querySelector(${JSON.stringify(sel)}); if(el){el.click(); return true;} return false;})()`);
  await sleep(700);
}

async function submitForm(sel) {
  const r = await evalJs(`(function(){var f=document.querySelector(${JSON.stringify(sel)}); if(!f) return false; f.submit(); return true;})()`);
  await sleep(1600);
  return r;
}

async function fill(sel, value) {
  await evalJs(`(function(){
    var el = document.querySelector(${JSON.stringify(sel)});
    if (!el) return false;
    el.focus(); el.value = ${JSON.stringify(value)};
    el.dispatchEvent(new Event('input', {bubbles:true}));
    el.dispatchEvent(new Event('change', {bubbles:true}));
    return true;
  })()`);
  await sleep(200);
}

/* ---------------------------------------------------------------- */
console.log('演示脚本开始…');

// 1 首页
await go(BASE + '/index.jsp', 1400);
await shot('home');

// 2 首页下滑看商品
await evalJs('window.scrollTo({top:820,behavior:"instant"})');
await sleep(900);
await shot('home-goods');

// 3 分类：河南特产
await go(BASE + '/category.jsp?cat=specialty', 1100);
await shot('category');

// 4 商品详情（道口烧鸡礼盒 id=7）
await go(BASE + '/detail.jsp?id=7', 1100);
await shot('detail');

// 5 加入购物车
await hover('[data-add-cart]');
await click('[data-add-cart]');
await sleep(500);
await shot('detail-addcart');

// 6 购物车
await go(BASE + '/cart.jsp', 1100);
await shot('cart');

// 7 修改数量
await hover('.qty [data-step="1"]');
await click('.qty [data-step="1"]');
await sleep(700);
await shot('cart-qty');

// 8 填收货信息
await evalJs('window.scrollTo({top:document.body.scrollHeight,behavior:"instant"})');
await sleep(500);
await fill('input[name="receiver"]', '秦建业');
await fill('input[name="phone"]', '13803738888');
await fill('input[name="address"]', '河南省新乡市红旗区华兰大道369号 新乡工程学院 3号楼502');
await sleep(400);
await shot('checkout-form');

// 9 提交订单
await hover('form button[type="submit"]');
await submitForm('form[method="post"]');
await shot('order-ok');

// 10 后台登录页
await go(BASE + '/admin/login.jsp', 1100);
await shot('admin-login');

// 11 登录
await fill('input[name="username"]', 'admin');
await fill('input[name="password"]', '123456');
await sleep(300);
await hover('button[type="submit"]');
await submitForm('form[action*="do_login"]');
await shot('admin-home');

// 12 商品列表搜索
await evalJs('window.scrollTo({top:0,behavior:"instant"})');
await sleep(400);
await shot('admin-list');

// 13 新增商品表单
await go(BASE + '/admin/product_form.jsp', 1100);
await shot('admin-form');

// 14 库存出入库
await go(BASE + '/admin/stock.jsp', 1200);
await shot('admin-stock');

// 15 做一次入库（数量 +5）
await fill('input[name="qty"]', '5');
await fill('input[name="remark"]', '演示入库：双十一补货');
await sleep(300);
await hover('button[type="submit"]');
await submitForm('form[action*="stock"]');
await shot('admin-stock-done');

// 16 订单列表
await go(BASE + '/admin/orders.jsp', 1200);
await shot('admin-orders');

console.log(`共 ${n} 帧，输出目录：${OUT}`);
ws.close();
process.exit(0);
