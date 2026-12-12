/* 秦小建严选 · 前端交互（原生 JS，无框架依赖） */
(function () {
  'use strict';

  /* ---------- 数量步进器 ---------- */
  document.addEventListener('click', function (e) {
    var btn = e.target.closest('[data-step]');
    if (!btn) return;
    e.preventDefault();
    var wrap = btn.closest('.qty');
    if (!wrap) return;
    var input = wrap.querySelector('input');
    var step = parseInt(btn.getAttribute('data-step'), 10) || 0;
    var min = parseInt(wrap.getAttribute('data-min') || '1', 10);
    var max = parseInt(wrap.getAttribute('data-max') || '999', 10);
    var v = parseInt(input.value, 10) || min;
    v += step;
    if (v < min) v = min;
    if (v > max) v = max;
    input.value = v;
    input.dispatchEvent(new Event('change', { bubbles: true }));
    var target = wrap.getAttribute('data-target');
    if (target) {
      var el = document.querySelector(target);
      if (el) el.textContent = v;
    }
  });

  /* ---------- toast ---------- */
  window.pdlToast = function (msg) {
    var t = document.querySelector('.toast');
    if (!t) {
      t = document.createElement('div');
      t.className = 'toast';
      t.setAttribute('role', 'status');
      t.setAttribute('aria-live', 'polite');
      t.setAttribute('aria-atomic', 'true');
      document.body.appendChild(t);
    }
    t.textContent = msg;
    t.classList.add('show');
    clearTimeout(t._timer);
    t._timer = setTimeout(function () { t.classList.remove('show'); }, 2200);
  };

  /* ---------- 加入购物车（详情页 / 列表页统一走这个） ---------- */
  document.addEventListener('click', function (e) {
    var btn = e.target.closest('[data-add-cart]');
    if (!btn) return;
    e.preventDefault();
    var id = btn.getAttribute('data-add-cart');
    var qty = 1;
    var wrap = btn.closest('.buy-row');
    if (wrap) {
      var input = wrap.querySelector('.qty input');
      if (input) qty = parseInt(input.value, 10) || 1;
    }
    if (btn.disabled) return;
    btn.disabled = true;
    btn.classList.add('is-loading');
    fetch(btn.getAttribute('data-url') || ('cart.jsp?action=add&id=' + id + '&qty=' + qty), {
      headers: { 'X-Requested-With': 'fetch' }
    }).then(function (r) {
      if (!r.ok) throw new Error('failed');
      return r.text();
    }).then(function (txt) {
      var parts = txt.trim().split(':');
      var state = parts[0] || '';
      var count = parts.length > 1 ? parts[1] : state;
      var badge = document.querySelector('.cart-btn__badge');
      if (badge && /^\d+$/.test(count)) badge.textContent = count;
      if (state === 'OK' || /^\d+$/.test(state)) {
        window.pdlToast('已加入购物车 · 不满意随时退');
        btn.classList.add('is-added');
        setTimeout(function () { btn.classList.remove('is-added'); }, 800);
      } else if (state === 'LIMIT') {
        window.pdlToast('已达到现有库存上限，购物车里已经保留可购买数量');
      } else if (state === 'SOLD_OUT') {
        window.pdlToast('这件商品已售罄，补货后再来看看');
      } else {
        window.pdlToast('商品已下架或不存在，换一件看看吧');
      }
    }).catch(function () {
      location.href = 'cart.jsp?action=add&id=' + id + '&qty=' + qty;
    }).finally(function () {
      btn.disabled = false;
      btn.classList.remove('is-loading');
    });
  });

  /* ---------- 商品图片加载失败时统一显示占位图 ---------- */
  function fallbackProductImage(img) {
    if (!img || img.getAttribute('data-image-fallback') === '1') return;
    var fallbackSrc = img.getAttribute('data-fallback-src');
    if (fallbackSrc && img.getAttribute('data-image-fallback') !== 'legacy') {
      img.setAttribute('data-image-fallback', 'legacy');
      img.src = fallbackSrc;
      return;
    }
    var host = document.querySelector('[data-product-placeholder]');
    if (!host) return;
    img.setAttribute('data-image-fallback', '1');
    img.src = host.getAttribute('data-product-placeholder');
  }

  document.addEventListener('error', function (e) {
    var img = e.target;
    if (img && img.tagName === 'IMG' && (img.getAttribute('src') || '').indexOf('/images/products/') >= 0) {
      fallbackProductImage(img);
    }
  }, true);

  function scanProductImages() {
    document.querySelectorAll('img[src*="/images/products/"]').forEach(function (img) {
      if (img.complete && img.naturalWidth === 0) fallbackProductImage(img);
    });
  }

  scanProductImages();
  window.addEventListener('load', scanProductImages);

  /* ---------- 滚动淡入 ---------- */
  var io = 'IntersectionObserver' in window ? new IntersectionObserver(function (entries) {
    entries.forEach(function (en) {
      if (en.isIntersecting) {
        en.target.classList.add('in');
        io.unobserve(en.target);
      }
    });
  }, { threshold: 0.08 }) : null;

  document.querySelectorAll('.card, .cat, .bro, .quote, .promise').forEach(function (el) {
    if (io) io.observe(el);
    else el.classList.add('in');
  });

  /* ---------- 确认删除 ---------- */
  document.addEventListener('click', function (e) {
    var el = e.target.closest('[data-confirm]');
    if (!el) return;
    if (!confirm(el.getAttribute('data-confirm'))) {
      e.preventDefault();
      e.stopPropagation();
    }
  });

  /* ---------- 表单重复提交保护 ---------- */
  document.querySelectorAll('form[data-guard]').forEach(function (f) {
    f.addEventListener('submit', function () {
      var btn = f.querySelector('button[type=submit]');
      if (btn) {
        btn.disabled = true;
        btn.dataset.text = btn.textContent;
        btn.textContent = '处理中…';
      }
    });
  });
})();
