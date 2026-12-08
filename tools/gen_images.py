#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
秦小建严选 · SVG 插画生成器
=========================
运行:
    python tools/gen_images.py

输出:
    web/images/products/*.svg   25 张商品插画
    web/images/mascots/*.svg    3 张三胖吉祥物

设计约定（全站统一，改这里即全局生效）:
  * 600 x 600 viewBox，透明背景（卡片自带暖色渐变底，插画不能自带大色块）
  * 扁平插画：圆润几何 + 同色系 3 层明暗（base / lt / dk）+ 一处白色高光
  * 底部柔和椭圆投影 <ellipse fill="url(#shadow)" opacity=".12">
  * 主体居中，约占画布 68%~80%，四周留白
  * 颜色全部从品牌色派生：橙 #ff6b2c / 金 #ffc24b / 绿 #1f5f46 / 米白 #fff3e6
  * 描边统一：比填充深约 20%，stroke-width 4~6，圆角收边、无尖角
  * 禁止外链/位图：只用内联几何图形 + 本地渐变

脚本幂等：重复运行直接覆盖同名文件。全部资产由本文件参数化拼装，
改一个 helper 就能统一调整 28 张图的风格。
"""

import colorsys
import math
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parent.parent
IMAGES = ROOT / "web" / "images"
PRODUCT_DIR = IMAGES / "products"
MASCOT_DIR = IMAGES / "mascots"


# ---------------------------------------------------------------- 颜色工具
def _rgb(c):
    c = c.lstrip("#")
    if len(c) == 3:
        c = "".join(ch * 2 for ch in c)
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def _hex(rgb):
    return "#%02x%02x%02x" % tuple(max(0, min(255, int(round(v)))) for v in rgb)


def mix(a, b, t):
    """线性混色：t=0 取 a，t=1 取 b。"""
    ra, rb = _rgb(a), _rgb(b)
    return _hex(tuple(ra[i] + (rb[i] - ra[i]) * t for i in range(3)))


def lighten(c, t=0.20):
    return mix(c, "#ffffff", t)


def darken(c, t=0.20):
    """描边/暗部统一用它：比填充深约 20%~38%。"""
    return mix(c, "#20150c", t)


def rot(c, deg):
    """色相旋转：从一个品牌色派生不同商品的色相（明度/饱和度手感保留）。"""
    r, g, b = [v / 255.0 for v in _rgb(c)]
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    h = (h + deg / 360.0) % 1.0
    r, g, b = colorsys.hls_to_rgb(h, l, s)
    return _hex((r * 255, g * 255, b * 255))


ORANGE = "#ff6b2c"          # 品牌橙
GOLD = "#ffc24b"            # 品牌金
GREEN = "#1f5f46"           # 品牌绿
CREAM = "#fff3e6"           # 品牌米白
INK = "#2a1f16"             # 深色：眼睛、五官
BLUSH = "#ffb0bf"           # 腮红粉
GOLD_DK = darken(GOLD, 0.24)
GREEN_DK = darken(GREEN, 0.26)


class Tone:
    """一套同色系配色：主色 + 明暗层 + 描边色 + 强调色。"""

    def __init__(self, base, accent=None):
        self.base = base
        self.lt = lighten(base, 0.18)
        self.lt2 = lighten(base, 0.38)
        self.pale = lighten(base, 0.62)
        self.dk = darken(base, 0.20)
        self.deep = darken(base, 0.38)
        self.st = darken(base, 0.26)          # 描边：比填充深约 20%
        self.accent = accent or GOLD


# ---------------------------------------------------------------- 数值格式化
def _n(v):
    if isinstance(v, float):
        s = ("%.2f" % v).rstrip("0").rstrip(".")
        return s if s not in ("", "-0") else "0"
    return str(v)


def R(v):
    """路径坐标取一位小数，避免 d 属性过长。"""
    return round(v, 1)


def _stroke(stroke, sw, dash=None):
    if not stroke:
        return ""
    s = ' stroke="%s" stroke-width="%s" stroke-linejoin="round"' % (stroke, _n(sw))
    if dash:
        s += ' stroke-dasharray="%s"' % dash
    return s


def _op(o):
    return "" if o is None else ' opacity="%s"' % _n(o)


# ---------------------------------------------------------------- SVG 图元
def ell(cx, cy, rx, ry, fill, stroke=None, sw=4, opacity=None, rotate=None, dash=None):
    tr = ' transform="rotate(%s %s %s)"' % (_n(rotate), _n(cx), _n(cy)) if rotate else ""
    return ('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"%s%s%s/>'
            % (_n(cx), _n(cy), _n(rx), _n(ry), fill, _stroke(stroke, sw, dash), _op(opacity), tr))


def circ(cx, cy, r, fill, stroke=None, sw=4, opacity=None, dash=None):
    return ell(cx, cy, r, r, fill, stroke, sw, opacity, dash=dash)


def rect(x, y, w, h, rx=0, fill="none", stroke=None, sw=4, opacity=None,
         rotate=None, cx=None, cy=None, dash=None):
    tr = ""
    if rotate is not None:
        ccx = x + w / 2.0 if cx is None else cx
        ccy = y + h / 2.0 if cy is None else cy
        tr = ' transform="rotate(%s %s %s)"' % (_n(rotate), _n(ccx), _n(ccy))
    return ('<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s"%s%s%s/>'
            % (_n(x), _n(y), _n(w), _n(h), _n(rx), fill, _stroke(stroke, sw, dash), _op(opacity), tr))


def path(d, fill="none", stroke=None, sw=4, dash=None, opacity=None,
         cap="round", fill_opacity=None, transform=None):
    fo = "" if fill_opacity is None else ' fill-opacity="%s"' % _n(fill_opacity)
    cp = ' stroke-linecap="%s"' % cap if cap else ""
    tr = ' transform="%s"' % transform if transform else ""
    return '<path d="%s" fill="%s"%s%s%s%s/>' % (d, fill, fo, _stroke(stroke, sw, dash), cp, _op(opacity) + tr)


def line(x1, y1, x2, y2, stroke, sw=4, opacity=None, dash=None):
    return path("M%s %s L%s %s" % (_n(x1), _n(y1), _n(x2), _n(y2)),
                stroke=stroke, sw=sw, opacity=opacity, dash=dash)


def grp(children, transform=None, opacity=None):
    inner = "\n    ".join(c for c in children if c)
    tr = ' transform="%s"' % transform if transform else ""
    return '<g%s%s>\n    %s\n  </g>' % (tr, _op(opacity), inner)


# ---------------------------------------------------------------- 通用装饰件
DEFS_SHADOW = ('    <radialGradient id="shadow" cx="50%" cy="50%" r="50%">\n'
               '      <stop offset="0%" stop-color="#20150c" stop-opacity=".85"/>\n'
               '      <stop offset="55%" stop-color="#20150c" stop-opacity=".38"/>\n'
               '      <stop offset="100%" stop-color="#20150c" stop-opacity="0"/>\n'
               '    </radialGradient>')

WEAVE_DEFS = ('    <pattern id="weave" width="26" height="26" patternUnits="userSpaceOnUse">\n'
              '      <path d="M0 7 H26" stroke="#20150c" stroke-opacity=".12" stroke-width="4"/>\n'
              '      <path d="M0 19 H26" stroke="#ffffff" stroke-opacity=".22" stroke-width="4"/>\n'
              '    </pattern>')


def shadow(cx=300, cy=506, rx=150, ry=26, opacity=".12"):
    """底部柔和椭圆投影（28 张图统一配方）。"""
    return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="url(#shadow)" opacity="%s"/>' % (
        _n(cx), _n(cy), _n(rx), _n(ry), opacity)


def hl(cx, cy, rx, ry, rotate=-28, opacity=0.5):
    """白色高光：每张图只放一处主高光，避免画面发灰。"""
    return ell(cx, cy, rx, ry, "#ffffff", opacity=opacity, rotate=rotate)


def star(cx, cy, r, fill, opacity=None, rotate=0):
    pts = []
    for i in range(8):
        ang = math.radians(-90 + i * 45)
        rr = r if i % 2 == 0 else r * 0.40
        pts.append("%s,%s" % (R(cx + rr * math.cos(ang)), R(cy + rr * math.sin(ang))))
    tr = "rotate(%s %s %s)" % (rotate, cx, cy) if rotate else None
    return path("M" + " L".join(pts) + " Z", fill=fill, opacity=opacity, transform=tr)


def leaf(cx, cy, w, h, fill, rotate=0, stroke=None):
    """叶片：两段对称贝塞尔，用于茶叶/葡萄叶/香皂花。"""
    d = ("M%s %s C%s %s %s %s %s %s C%s %s %s %s %s %s Z"
         % (R(cx - w / 2), R(cy),
            R(cx - w / 4), R(cy - h * 0.72), R(cx + w / 4), R(cy - h * 0.72), R(cx + w / 2), R(cy),
            R(cx + w / 4), R(cy + h * 0.72), R(cx - w / 4), R(cy + h * 0.72), R(cx - w / 2), R(cy)))
    tr = "rotate(%s %s %s)" % (rotate, cx, cy) if rotate else None
    return path(d, fill=fill, stroke=stroke, sw=3, transform=tr)


def petals(cx, cy, dist, r, fill, n=5, rotate=0, opacity=None):
    out = []
    for i in range(n):
        ang = math.radians(rotate + i * 360.0 / n - 90)
        out.append(circ(cx + dist * math.cos(ang), cy + dist * math.sin(ang), r, fill, opacity=opacity))
    return grp(out)


def peanut(cx, cy, r, fill, rotate=0):
    """花生：两个圆瓣 + 中间收腰。"""
    parts = [ell(cx - r * 0.60, cy, r * 0.62, r * 0.88, fill),
             ell(cx + r * 0.60, cy, r * 0.62, r * 0.88, fill),
             ell(cx, cy, r * 0.52, r * 0.60, fill)]
    tr = "rotate(%s %s %s)" % (rotate, cx, cy) if rotate else None
    return grp(parts, transform=tr)


def glove(cx, cy, t, rot=0, fill=None, stroke=None):
    """洗碗手套：四指 + 手掌 + 拇指 + 袖口。"""
    f = fill or t.base
    s = stroke or t.st
    parts = []
    xs = cx - 58
    for i, h in enumerate((104, 124, 112, 92)):
        parts.append(rect(xs + i * 30, cy - 14 - h, 26, h + 26, 13, f, s, 4))
    parts.append(rect(cx - 62, cy - 16, 124, 142, 58, f, s, 4))
    parts.append(rect(cx - 96, cy + 34, 26, 78, 13, f, s, 4, rotate=-26, cx=cx - 83, cy=cy + 73))
    parts.append(rect(cx - 70, cy + 112, 140, 58, 22, lighten(f, 0.28), s, 4))
    for i in range(3):
        parts.append(path("M%s %s v32" % (R(cx - 44 + i * 44), R(cy + 126)), stroke=s, sw=3, opacity=.45))
    for i in range(3):
        for j in range(3):
            parts.append(circ(cx - 26 + i * 26, cy + 22 + j * 26, 5, "#ffffff", opacity=.24))
    tr = "rotate(%s %s %s)" % (rot, cx, cy) if rot else None
    return grp(parts, transform=tr)


def plush_face(cx, cy, r, t, style="dapang"):
    """三胖家族通用脸：圆脸 + 口鼻 + 腮红 + 眼睛，三种性格各一套五官。"""
    s = []
    ey = cy - r * 0.08
    ex = r * 0.33
    # 口鼻区：三胖脸型窄一点，避免和眼镜叠成一片
    if style == "sanpang":
        s.append(ell(cx, cy + r * 0.34, r * 0.38, r * 0.26, CREAM))
    else:
        s.append(ell(cx, cy + r * 0.30, r * 0.46, r * 0.34, CREAM))
    s.append(ell(cx - r * 0.60, cy + r * 0.28, r * 0.19, r * 0.12, BLUSH, opacity=.72))
    s.append(ell(cx + r * 0.60, cy + r * 0.28, r * 0.19, r * 0.12, BLUSH, opacity=.72))

    if style == "dapang":
        # 大胖：小眼睛、憨厚、微笑
        for sx in (-1, 1):
            s.append(ell(cx + sx * ex, ey, r * 0.068, r * 0.095, INK))
            s.append(circ(cx + sx * ex - r * 0.022, ey - r * 0.035, r * 0.022, "#ffffff", opacity=.85))
        s.append(ell(cx, cy + r * 0.15, r * 0.085, r * 0.062, t.dk))
        s.append(path("M%s %s v%s" % (R(cx), R(cy + r * 0.21), R(r * 0.05)),
                      stroke=t.deep, sw=max(3, r * 0.04)))
        s.append(path("M%s %s q%s %s %s 0 q%s %s %s 0"
                      % (R(cx - r * 0.17), R(cy + r * 0.30), R(r * 0.085), R(r * 0.11), R(r * 0.17),
                         R(r * 0.085), R(r * 0.11), R(r * 0.17)),
                      stroke=t.deep, sw=max(3.5, r * 0.042)))

    elif style == "xiaopang":
        # 小胖：一只眼弯成月牙（眨眼）、张嘴大笑
        s.append(ell(cx - ex, ey, r * 0.10, r * 0.115, INK))
        s.append(circ(cx - ex - r * 0.03, ey - r * 0.04, r * 0.03, "#ffffff", opacity=.9))
        s.append(path("M%s %s q%s %s %s 0"
                      % (R(cx + ex - r * 0.09), R(ey), R(r * 0.09), R(-r * 0.075), R(r * 0.18)),
                      stroke=t.deep, sw=max(4, r * 0.05)))
        s.append(path("M%s %s q%s %s %s 0 Z"
                      % (R(cx - r * 0.16), R(cy + r * 0.25), R(r * 0.16), R(r * 0.22), R(r * 0.32)),
                      fill=t.deep))
        s.append(ell(cx, cy + r * 0.39, r * 0.07, r * 0.045, BLUSH, opacity=.9))

    else:
        # 三胖：圆眼镜 + 机灵的坏笑
        for sx in (-1, 1):
            s.append(circ(cx + sx * ex, ey, r * 0.21, "#ffffff", t.deep, max(4, r * 0.045), opacity=.22))
            s.append(ell(cx + sx * ex, ey + r * 0.01, r * 0.06, r * 0.075, INK))
            s.append(path("M%s %s L%s %s"
                          % (R(cx + sx * ex - r * 0.10), R(ey - r * 0.02),
                             R(cx + sx * ex - r * 0.02), R(ey - r * 0.11)),
                          stroke="#ffffff", sw=max(2.5, r * 0.02), opacity=.75))
        s.append(path("M%s %s H%s" % (R(cx - r * 0.13), R(ey), R(cx + r * 0.13)),
                      stroke=t.deep, sw=max(3.5, r * 0.04)))
        s.append(path("M%s %s h%s" % (R(cx - ex - r * 0.21), R(ey), R(-r * 0.10)),
                      stroke=t.deep, sw=max(3, r * 0.03)))
        s.append(path("M%s %s h%s" % (R(cx + ex + r * 0.21), R(ey), R(r * 0.10)),
                      stroke=t.deep, sw=max(3, r * 0.03)))
        s.append(ell(cx, cy + r * 0.20, r * 0.07, r * 0.05, t.dk))
        s.append(path("M%s %s q%s %s %s %s"
                      % (R(cx - r * 0.14), R(cy + r * 0.33), R(r * 0.14), R(r * 0.10), R(r * 0.28), R(-r * 0.02)),
                      stroke=t.deep, sw=max(3.5, r * 0.042)))
    return grp(s)


# ---------------------------------------------------------------- 文档包装
def svg(label, body, extra_defs=""):
    defs = DEFS_SHADOW + (("\n" + extra_defs) if extra_defs else "")
    body = "\n  ".join(x for x in body if x)
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 600" width="600" height="600"'
            ' role="img" aria-label="%s">\n'
            '  <title>%s</title>\n'
            '  <defs>\n%s\n  </defs>\n'
            '  %s\n'
            '</svg>\n' % (label, label, defs, body))


# ================================================================ 商品图
def p01(t):
    """大胖毛绒玩偶：圆脑袋 + 两只耳朵 + 眼睛 + 腮红 + 小身体。"""
    e = [shadow(300, 512, 152, 26)]
    for ex in (186, 414):
        e.append(circ(ex, 148, 58, t.dk, t.st, 5))
        e.append(circ(ex, 148, 30, t.pale))
    e.append(ell(252, 480, 54, 30, t.dk, t.st, 4))
    e.append(ell(348, 480, 54, 30, t.dk, t.st, 4))
    e.append(rect(196, 330, 208, 152, 72, t.lt, t.st, 5))
    e.append(ell(172, 388, 30, 46, t.lt, t.st, 5, rotate=16))
    e.append(ell(428, 388, 30, 46, t.lt, t.st, 5, rotate=-16))
    e.append(ell(300, 412, 62, 44, CREAM, opacity=.75))
    e.append(circ(300, 244, 138, t.base, t.st, 5))
    e.append(plush_face(300, 244, 138, t, "dapang"))
    e.append(hl(236, 176, 46, 26, -32, .48))
    return svg("秦小建严选 · 大胖毛绒玩偶", e)


def p02(t):
    """小胖毛绒挂件：举着手 + 眨眼 + 金属挂扣。"""
    e = [shadow(300, 508, 124, 22)]
    e.append(circ(300, 134, 26, "none", "#b9c1ca", 11))
    e.append(rect(291, 156, 18, 24, 8, "#b9c1ca"))
    for ex in (206, 394):
        e.append(circ(ex, 214, 46, t.dk, t.st, 4))
        e.append(circ(ex, 214, 24, t.pale))
    e.append(ell(266, 470, 40, 22, t.dk, t.st, 4))
    e.append(ell(334, 470, 40, 22, t.dk, t.st, 4))
    e.append(rect(216, 352, 168, 128, 58, t.lt, t.st, 5))
    e.append(ell(214, 396, 24, 38, t.lt, t.st, 4, rotate=12))
    e.append(rect(396, 252, 38, 158, 19, t.lt, t.st, 4, rotate=28, cx=415, cy=331))
    e.append(circ(456, 250, 28, t.lt, t.st, 4))
    for i in range(3):
        e.append(circ(444 + i * 12, 226 + abs(i - 1) * 8, 9, t.lt, t.st, 3))
    e.append(circ(300, 272, 120, t.base, t.st, 5))
    e.append(plush_face(300, 272, 120, t, "xiaopang"))
    e.append(hl(238, 206, 42, 24, -32, .45))
    e.append(star(462, 190, 24, GOLD))
    return svg("秦小建严选 · 小胖毛绒挂件", e)


def p03(t):
    """三胖抱枕：圆角方形 + 缝线 + 大脸（戴圆眼镜）。"""
    e = [shadow(300, 512, 160, 28)]
    for ex in (150, 450):
        e.append(circ(ex, 178, 44, t.dk, t.st, 4))
    e.append(rect(118, 172, 364, 328, 78, t.base, t.st, 6))
    e.append(rect(148, 202, 304, 268, 54, "none", t.lt2, 4, dash="12 12", opacity=.85))
    e.append(ell(300, 468, 128, 22, t.deep, opacity=.16))
    for cx, cy in ((132, 186), (468, 186), (132, 486), (468, 486)):
        e.append(circ(cx, cy, 13, t.lt))
    e.append(plush_face(300, 320, 116, t, "sanpang"))
    e.append(hl(228, 250, 44, 24, -30, .42))
    return svg("秦小建严选 · 三胖抱枕", e)


def p04(t):
    """三胖帆布包：提手 + 袋身 + 印花 + 缝线。"""
    e = [shadow(300, 516, 162, 26)]
    e.append(path("M214 268 C214 158 300 156 300 268", stroke=t.dk, sw=22))
    e.append(path("M300 268 C300 156 386 158 386 268", stroke=t.dk, sw=22))
    e.append(rect(158, 258, 284, 244, 26, t.base, t.st, 6))
    e.append(path("M158 286 L198 286 L198 500 L184 500 Q158 500 158 474 Z", fill=t.deep, opacity=.20))
    e.append(path("M442 286 L402 286 L402 500 L416 500 Q442 500 442 474 Z", fill=t.deep, opacity=.20))
    e.append(rect(158, 258, 284, 30, 15, t.deep, opacity=.45))
    e.append(rect(178, 300, 244, 178, 18, "none", t.lt2, 3, dash="10 10", opacity=.7))
    e.append(circ(300, 396, 76, CREAM))
    e.append(circ(276, 384, 7, INK))
    e.append(circ(324, 384, 7, INK))
    e.append(circ(258, 408, 10, BLUSH, opacity=.85))
    e.append(circ(342, 408, 10, BLUSH, opacity=.85))
    e.append(path("M286 408 q14 16 28 0", stroke=INK, sw=5))
    e.append(hl(224, 340, 40, 22, -24, .34))
    return svg("秦小建严选 · 三胖帆布包", e)


def p05(t):
    """胖东来同款购物袋：编织纹梯形袋身 + 双提手。"""
    bag = "M186 250 L414 250 L448 496 Q448 510 434 510 L166 510 Q152 510 152 496 Z"
    e = [shadow(300, 518, 168, 26)]
    e.append(path("M212 268 C212 176 288 176 288 268", stroke=t.dk, sw=18))
    e.append(path("M312 268 C312 176 388 176 388 268", stroke=t.dk, sw=18))
    e.append(path(bag, fill=t.base, stroke=t.st, sw=6))
    e.append(path(bag, fill="url(#weave)"))
    e.append(path("M186 250 L414 250 L420 290 L180 290 Z", fill=t.deep, opacity=.42))
    e.append(circ(300, 396, 66, CREAM, opacity=.95))
    e.append(circ(278, 386, 6, INK))
    e.append(circ(322, 386, 6, INK))
    e.append(circ(262, 406, 8, BLUSH, opacity=.85))
    e.append(circ(338, 406, 8, BLUSH, opacity=.85))
    e.append(path("M288 408 q12 12 24 0", stroke=INK, sw=4))
    e.append(hl(226, 336, 42, 22, -22, .28))
    return svg("秦小建严选 · 胖东来同款购物袋", e, extra_defs=WEAVE_DEFS)


def p06(t):
    """盲盒：立体方盒 + 问号 + 虚线光圈。"""
    e = [shadow(300, 514, 152, 26)]
    e.append(rect(102, 128, 396, 396, 54, "none", t.accent, 6, dash="16 22", opacity=.5, rotate=6))
    e.append(path("M176 226 L246 180 L492 180 L422 226 Z", fill=t.lt, stroke=t.st, sw=5))
    e.append(path("M422 226 L492 180 L492 404 L422 466 Z", fill=t.dk, stroke=t.st, sw=5))
    e.append(rect(176, 226, 246, 240, 24, t.base, t.st, 5))
    e.append(path("M266 292 C266 252 300 236 326 250 C352 264 348 300 322 312 C306 320 300 330 300 344",
                  stroke=CREAM, sw=26))
    e.append(circ(300, 394, 17, CREAM))
    e.append(star(474, 322, 26, t.accent, rotate=10))
    e.append(star(150, 300, 17, t.accent, opacity=.8, rotate=-8))
    e.append(hl(222, 248, 36, 16, -18, .4))
    return svg("秦小建严选 · 三胖盲盒手办", e)


def p07(t):
    """道口烧鸡礼盒：方盒 + 丝带 + 蝴蝶结 + 烧鸡标签。"""
    e = [shadow(300, 518, 164, 28)]
    e.append(ell(262, 198, 38, 26, GOLD, GOLD_DK, 4, rotate=-18))
    e.append(ell(338, 198, 38, 26, GOLD, GOLD_DK, 4, rotate=18))
    e.append(circ(300, 200, 16, GOLD_DK))
    e.append(rect(148, 218, 304, 74, 20, t.dk, t.st, 6))
    e.append(rect(166, 284, 268, 214, 20, t.base, t.st, 6))
    e.append(rect(282, 218, 36, 280, 6, GOLD, GOLD_DK, 4))
    e.append(circ(300, 380, 74, CREAM, t.dk, 4))
    # 简笔烧鸡：尾 + 身体 + 脖子 + 头 + 鸡冠 + 喙
    e.append(path("M240 392 q-20 -6 -28 -26 q22 4 34 16", fill="#a9582c", stroke="#8a4620", sw=3))
    e.append(ell(292, 392, 52, 38, "#c9743d", "#9c5228", 3))
    e.append(rect(316, 352, 26, 26, 9, "#c9743d", "#9c5228", 3, rotate=-28, cx=329, cy=365))
    e.append(circ(340, 354, 24, "#e09055", "#9c5228", 3))
    e.append(circ(344, 336, 9, "#e0442c"))
    e.append(path("M356 354 L372 348 L358 362 Z", fill="#f0a13a"))
    e.append(circ(346, 350, 4.5, INK))
    e.append(path("M264 380 q22 -10 44 2", stroke="#a9582c", sw=4, opacity=.8))
    e.append(hl(216, 322, 44, 16, -10, .3))
    return svg("秦小建严选 · 道口烧鸡礼盒", e)


def p08(t):
    """原阳大米袋：真空砖包装 + 透明窗 + 绿色标签带。"""
    e = [shadow(300, 518, 152, 26)]
    e.append(rect(188, 206, 224, 296, 34, t.pale, t.st, 6))
    e.append(rect(206, 220, 16, 96, 8, "#ffffff", opacity=.35))
    e.append(rect(212, 226, 176, 84, 18, "#fdf1dd", "#e6d5b8", 3))
    for i in range(14):
        x = 226 + (i % 7) * 22
        y = 252 + (i // 7) * 30
        e.append(ell(x, y, 11, 6, "#ffffff", "#e9d7b6", 2, rotate=(i * 17) % 60 - 30))
    e.append(rect(188, 330, 224, 104, 0, t.base))
    e.append(rect(188, 330, 224, 8, 0, t.deep, opacity=.45))
    e.append(rect(188, 426, 224, 8, 0, t.deep, opacity=.45))
    e.append(circ(300, 382, 44, CREAM))
    for dx, dy, rg in ((-14, -6, -20), (6, -12, 12), (16, 8, -8)):
        e.append(ell(300 + dx, 382 + dy, 15, 7, "#e8d3ae", rotate=rg))
    e.append(rect(170, 164, 260, 52, 12, t.lt, t.st, 5))
    e.append(path("M180 178 H420", stroke=t.st, sw=3, dash="12 10", opacity=.6))
    return svg("秦小建严选 · 原阳大米", e)


def p09(t):
    """辉县山楂条：四条斜叠成堆 + 山楂果 + 牛皮纸袋。"""
    e = [shadow(300, 514, 152, 26)]
    e.append(rect(320, 214, 152, 208, 20, "#e7c79a", "#c8a271", 5, rotate=10, cx=396, cy=318))
    e.append(rect(320, 214, 152, 32, 10, "#f2dcbb", rotate=10, cx=396, cy=318))
    bars = ((-10, 282, 424, t.dk), (-6, 296, 376, t.base), (-2, 306, 330, t.lt), (2, 296, 286, t.base))
    for ang, cx, cy, col in bars:
        e.append(rect(cx - 116, cy - 19, 232, 38, 19, col, t.st, 4, rotate=ang, cx=cx, cy=cy))
        for i in range(4):
            e.append(circ(cx - 76 + i * 50, cy - 2, 4.5, t.deep, opacity=.3))
    e.append(circ(238, 240, 28, t.deep))
    e.append(circ(292, 226, 21, t.base))
    e.append(circ(232, 232, 7, "#ffffff", opacity=.5))
    e.append(leaf(298, 196, 58, 24, "#5f9e3f", rotate=-14))
    e.append(leaf(268, 186, 42, 18, "#4d8a34", rotate=18))
    e.append(hl(232, 404, 36, 14, -26, .28))
    return svg("秦小建严选 · 辉县山楂条", e)


def p10(t):
    """信阳毛尖：茶叶罐 + 罐盖 + 金色标签带 + 徽章。"""
    e = [shadow(300, 514, 136, 24)]
    e.append(rect(196, 236, 208, 252, 28, t.base, t.st, 6))
    e.append(rect(196, 340, 208, 66, 0, GOLD))
    e.append(rect(196, 340, 208, 7, 0, GOLD_DK, opacity=.55))
    e.append(rect(196, 399, 208, 7, 0, GOLD_DK, opacity=.55))
    e.append(rect(182, 190, 236, 58, 18, t.dk, t.st, 6))
    e.append(ell(300, 194, 112, 13, t.lt, opacity=.55))
    e.append(circ(300, 302, 46, CREAM))
    e.append(leaf(300, 304, 64, 28, t.base, rotate=-12))
    e.append(path("M272 310 L328 298", stroke=CREAM, sw=3, opacity=.9))
    e.append(leaf(166, 468, 54, 22, t.dk, rotate=-22))
    e.append(leaf(192, 490, 38, 15, t.base, rotate=12))
    e.append(rect(212, 254, 16, 210, 8, "#ffffff", opacity=.26))
    return svg("秦小建严选 · 信阳毛尖", e)


def p11(t):
    """逍遥镇胡辣汤料：一碗热汤（冒热气）+ 后面斜靠的料包。"""
    e = [shadow(300, 520, 176, 26)]
    # 料包（右后）
    e.append(rect(336, 204, 156, 178, 16, t.lt, t.st, 5, rotate=14, cx=414, cy=293))
    e.append(rect(336, 204, 156, 28, 9, t.pale, rotate=14, cx=414, cy=293))
    e.append(circ(400, 282, 24, CREAM, opacity=.92))
    e.append(leaf(400, 282, 32, 14, t.dk, rotate=-20))
    # 碗身
    e.append(path("M120 380 C120 500 480 500 480 380 Z", fill=CREAM, stroke=t.st, sw=6))
    e.append(path("M164 410 C188 468 240 486 300 488", stroke="#ffffff", sw=10, opacity=.3))
    e.append(ell(300, 498, 78, 16, t.dk))
    # 碗口 + 汤面
    e.append(ell(300, 380, 180, 44, t.lt, t.st, 5))
    e.append(ell(300, 380, 158, 34, "#c9762e"))
    e.append(ell(300, 376, 126, 22, "#d98a3f", opacity=.8))
    # 配料：面筋、牛肉粒、木耳、黄花菜
    bits = ((-84, -8, 17, 11, "#edc47a"), (-40, 6, 14, 10, "#7a3f22"), (4, -12, 16, 10, "#3a2c25"),
            (48, 4, 15, 10, "#edc47a"), (88, -6, 12, 8, "#7a3f22"), (26, 14, 13, 8, "#d8c9a8"))
    for dx, dy, rx, ry, col in bits:
        e.append(ell(300 + dx, 380 + dy, rx, ry, col, rotate=(dx * 3) % 40 - 20))
    for x, y in ((258, 370), (338, 390)):
        e.append(ell(x, y, 7, 4, "#6aa63f", rotate=(x % 24) - 12))
    # 热气（最后画，越过料包边界也像烟火气）
    e.append(path("M252 332 q-18 -30 2 -56 q16 -20 4 -42", stroke="#ffffff", sw=8, opacity=.8))
    e.append(path("M312 324 q-18 -30 2 -56 q16 -20 4 -42", stroke="#ffffff", sw=8, opacity=.55))
    return svg("秦小建严选 · 逍遥镇胡辣汤料", e)


def p12(t):
    """开封花生糕：三层叠糕 + 花生 + 纸盒。"""
    e = [shadow(300, 516, 152, 26)]
    e.append(rect(238, 176, 196, 226, 22, "#e9d3ae", "#c9ab7c", 5, rotate=7, cx=336, cy=289))
    e.append(rect(238, 176, 196, 30, 10, "#f5e4c6", rotate=7, cx=336, cy=289))
    layers = ((150, 340, 300, 58, "#f3dfba", "#d7b98a"),
              (162, 286, 276, 56, "#f8e9cd", "#ddc299"),
              (174, 234, 252, 54, "#fdf3de", "#e2caa6"))
    for x, y, w, h, f, s in layers:
        e.append(rect(x, y, w, h, 20, f, s, 4))
        e.append(path("M%s %s H%s" % (R(x + 14), R(y + h - 14), R(x + w - 14)), stroke=s, sw=3, opacity=.7))
    e.append(peanut(250, 210, 20, "#d9a45e"))
    e.append(peanut(352, 206, 17, "#c78f4a"))
    for x, y in ((196, 470), (300, 488), (404, 462), (250, 492)):
        e.append(circ(x, y, 5, t.dk, opacity=.55))
    e.append(hl(220, 248, 40, 14, -10, .32))
    return svg("秦小建严选 · 开封花生糕", e)


def p13(t):
    """焦作铁棍山药：三根成束 + 绿色绑带 + 表皮斑点根须。"""
    e = [shadow(300, 514, 150, 26)]
    yams = ((238, 330, -8, "#c99a6b"), (300, 322, 0, "#d9ab79"), (360, 332, 8, "#bd8b5c"))
    for cx, cy, ang, col in yams:
        e.append(rect(cx - 38, cy - 150, 76, 300, 38, col, darken(col, .22), 4, rotate=ang, cx=cx, cy=cy))
        for i in range(5):
            e.append(ell(cx - 16 + (i % 3) * 16, cy - 90 + i * 46, 4, 6, darken(col, .35), opacity=.45))
        for i in range(3):
            e.append(path("M%s %s q-10 6 -6 14" % (R(cx - 30), R(cy - 40 + i * 60)),
                          stroke=darken(col, .3), sw=3, opacity=.55))
    e.append(rect(196, 318, 208, 34, 16, GREEN, GREEN_DK, 4))
    e.append(rect(196, 318, 208, 11, 5, lighten(GREEN, .18), opacity=.85))
    e.append(circ(406, 335, 13, lighten(GREEN, .1), GREEN_DK, 3))
    e.append(hl(214, 264, 22, 68, -4, .22))
    return svg("秦小建严选 · 焦作铁棍山药", e)


def p14(t):
    """现烤大列巴：圆顶长面包 + 三道划口 + 燕麦碎 + 麦穗装饰。"""
    e = [shadow(300, 518, 168, 26)]
    e.append(path("M148 500 V356 C148 268 232 214 300 214 S452 268 452 356 V500 Z",
                  fill=t.base, stroke=t.st, sw=6))
    e.append(path("M186 352 C200 288 244 246 300 246 C356 246 400 288 414 352 C380 336 220 336 186 352 Z",
                  fill=t.lt))
    for x in (232, 300, 368):
        e.append(rect(x - 52, 300, 104, 22, 11, CREAM, rotate=-16, cx=x, cy=311, opacity=.92))
    for x, y in ((368, 400), (392, 428), (346, 434), (188, 470)):
        e.append(ell(x, y, 9, 5, "#f0dcb8", rotate=(x % 40) - 20, opacity=.85))
    e.append(leaf(398, 456, 52, 20, "#c8a05c", rotate=-24, stroke=None))
    e.append(hl(214, 316, 44, 20, -22, .32))
    return svg("秦小建严选 · 现烤大列巴", e)


def p15(t):
    """卤味拼盘：盘子 + 鸭脖 + 豆干 + 藕片 + 翅尖。"""
    e = [shadow(300, 520, 186, 28)]
    # 盘子（盘底 + 盘心 + 酱汁浅浅一层）
    e.append(ell(300, 436, 202, 56, CREAM, "#e6d3bf", 5))
    e.append(ell(300, 430, 172, 42, "#f7ebdc"))
    e.append(ell(300, 424, 150, 32, "#eccba6", opacity=.6))
    # 鸭脖（两条交叠的弯条）
    e.append(path("M188 404 C244 360 356 360 412 400", stroke="#8f4a2c", sw=42))
    e.append(path("M188 404 C244 368 356 368 412 404", stroke="#a85c36", sw=22))
    # 豆干
    e.append(rect(206, 358, 88, 60, 14, "#a35c33", "#7d3f1f", 4, rotate=-14, cx=250, cy=388))
    e.append(rect(330, 350, 82, 58, 14, "#b46a3a", "#8a4a26", 4, rotate=12, cx=371, cy=379))
    # 藕片
    e.append(circ(300, 364, 40, "#f5e6cf", "#d9c3a3", 4))
    for i in range(8):
        ang = math.radians(i * 45)
        e.append(circ(300 + 20 * math.cos(ang), 364 + 20 * math.sin(ang), 5.5, "#e2cdae"))
    # 翅尖
    e.append(path("M344 438 q44 -26 74 -2", stroke="#7c3f22", sw=24))
    # 葱花香菜 + 芝麻
    for x, y in ((238, 428), (300, 444), (352, 430), (392, 448), (214, 404)):
        e.append(ell(x, y, 8, 4, "#6aa63f", rotate=(x % 30) - 15))
    for x, y in ((276, 400), (330, 396), (388, 408)):
        e.append(circ(x, y, 3, "#f7e6c8", opacity=.85))
    e.append(hl(330, 376, 30, 12, -18, .35))
    return svg("秦小建严选 · 卤味拼盘", e)


def p16(t):
    """阳光玫瑰葡萄：成串果粒 + 藤 + 叶。"""
    e = [shadow(300, 518, 148, 26)]
    e.append(path("M300 132 C300 174 296 202 292 226", stroke="#8a6a3f", sw=12))
    e.append(leaf(348, 170, 118, 56, "#6aa63f", rotate=-18))
    e.append(path("M300 158 L372 178", stroke="#4d8a34", sw=3, opacity=.6))
    berries = ((258, 268, t.dk), (342, 268, t.base),
               (212, 330, t.base), (300, 324, t.lt), (388, 330, t.dk),
               (256, 392, t.lt), (344, 392, t.base),
               (300, 452, t.dk))
    for cx, cy, col in berries:
        e.append(circ(cx, cy, 48, col, darken(col, .20), 3))
        e.append(ell(cx - 16, cy - 18, 14, 10, "#ffffff", opacity=.45, rotate=-26))
    e.append(hl(236, 300, 40, 22, -30, .24))
    return svg("秦小建严选 · 阳光玫瑰葡萄", e)


def p17(t):
    """鲜牛奶：屋顶盒 + 螺旋盖 + 绿色标签带 + 奶滴。"""
    e = [shadow(300, 518, 140, 26)]
    e.append(path("M192 256 L300 156 L408 256 Z", fill="#ffffff", stroke=t.st, sw=6))
    e.append(path("M300 156 V256", stroke=t.lt, sw=4, opacity=.85))
    e.append(rect(282, 120, 36, 30, 10, t.base, t.st, 4))
    e.append(ell(300, 120, 18, 7, t.dk))
    e.append(rect(198, 250, 204, 244, 18, "#ffffff", t.st, 6))
    e.append(rect(370, 258, 24, 226, 0, t.lt, opacity=.35))
    e.append(rect(198, 336, 204, 92, 0, t.base))
    e.append(rect(198, 428, 204, 10, 0, t.deep, opacity=.3))
    e.append(path("M300 356 C300 356 280 380 280 396 A20 20 0 0 0 320 396 C320 380 300 356 300 356 Z",
                  fill="#ffffff", opacity=.95))
    e.append(hl(232, 366, 26, 16, -20, .3))
    return svg("秦小建严选 · 鲜牛奶", e)


def p18(t):
    """竹纤维洗碗手套：两只手套 + 泡泡。"""
    e = [shadow(300, 518, 160, 26)]
    e.append(glove(372, 292, t, rot=12, fill=t.dk))
    e.append(glove(236, 276, t, rot=-10))
    e.append(circ(452, 206, 20, "none", t.lt2, 4, opacity=.8))
    e.append(circ(478, 252, 11, "none", t.lt2, 4, opacity=.65))
    e.append(hl(200, 322, 22, 44, -14, .28))
    return svg("秦小建严选 · 竹纤维洗碗手套", e)


def p19(t):
    """洗衣凝珠：半透明罐 + 彩色凝珠 + 盖子。"""
    e = [shadow(300, 518, 146, 26)]
    pods = ((252, 300, GOLD, "#ffe9bd"), (300, 252, "#ff8f5e", "#ffd7c2"),
            (348, 306, "#6fbf8f", "#d8f0e2"), (298, 358, "#9b7fd4", "#e2d8f6"))
    for cx, cy, c1, c2 in pods:
        e.append(circ(cx, cy, 34, c1))
        e.append(ell(cx, cy - 15, 25, 15, c2))
    e.append(rect(184, 232, 232, 262, 46, "#ffffff", opacity=.42))
    e.append(rect(184, 232, 232, 262, 46, "none", t.st, 6))
    e.append(rect(206, 400, 188, 74, 18, CREAM, opacity=.97))
    e.append(path("M300 416 C300 416 284 436 284 448 A16 16 0 0 0 316 448 C316 436 300 416 300 416 Z",
                  fill=t.base))
    e.append(path("M266 452 q34 14 68 0", stroke=t.lt2, sw=4, opacity=.8))
    e.append(rect(172, 188, 256, 60, 22, t.dk, t.st, 6))
    e.append(rect(188, 200, 224, 14, 7, t.lt, opacity=.5))
    e.append(circ(440, 468, 34, "#ff9a5c", darken("#ff9a5c", .20), 4))
    e.append(ell(440, 452, 24, 14, "#ffd3b8"))
    e.append(rect(208, 254, 16, 196, 8, "#ffffff", opacity=.35))
    return svg("秦小建严选 · 洗衣凝珠 30颗", e)


def p20(t):
    """纯棉毛巾两条装：两条折叠毛巾 + 横向条纹 + 吊牌。"""
    e = [shadow(300, 520, 162, 26)]
    # 下层毛巾
    e.append(rect(142, 368, 316, 120, 34, t.base, t.st, 5))
    # 上层毛巾
    e.append(rect(154, 264, 292, 116, 32, t.lt, t.st, 5))
    # 折叠边的柔软弧线
    e.append(path("M176 380 q62 -26 124 0 q62 26 124 0", stroke=t.deep, sw=4, opacity=.22))
    e.append(path("M186 300 q58 -22 114 0 q58 22 114 0", stroke=t.deep, sw=4, opacity=.18))
    # 横向条纹（毛巾的标志）
    e.append(rect(154, 322, 292, 18, 9, t.dk, opacity=.6))
    e.append(rect(154, 348, 292, 8, 4, t.dk, opacity=.35))
    e.append(rect(142, 426, 316, 18, 9, t.deep, opacity=.45))
    e.append(rect(142, 452, 316, 8, 4, t.deep, opacity=.28))
    # 吊牌
    e.append(path("M420 264 v-20", stroke=t.dk, sw=4))
    e.append(rect(408, 222, 26, 20, 6, t.pale, t.dk, 3))
    # 毛巾须边：一眼区分毛巾和书本/靠垫
    for i in range(7):
        e.append(rect(436, 272 + i * 15, 24, 9, 4, t.lt, t.st, 2))
        e.append(rect(448, 376 + i * 15, 24, 9, 4, t.base, t.st, 2))
    e.append(hl(300, 286, 66, 12, 0, .26))
    return svg("秦小建严选 · 纯棉毛巾两条装", e)


def p21(t):
    """尿素护手霜：软管 + 压封口 + 旋盖 + 标签。"""
    e = [shadow(300, 518, 130, 26)]
    e.append(rect(244, 448, 112, 56, 18, t.dk, t.st, 5))
    e.append(rect(258, 462, 84, 12, 6, t.lt, opacity=.45))
    e.append(path("M240 448 V246 Q240 196 300 196 Q360 196 360 246 V448 Z",
                  fill=t.base, stroke=t.st, sw=5))
    e.append(rect(236, 176, 128, 34, 10, t.lt, t.st, 4))
    for i in range(4):
        e.append(path("M%s 182 v22" % R(250 + i * 30), stroke=t.st, sw=3, opacity=.45))
    e.append(rect(252, 288, 96, 120, 20, CREAM, opacity=.97))
    e.append(path("M300 310 C300 310 284 332 284 344 A16 16 0 0 0 316 344 C316 332 300 310 300 310 Z",
                  fill=t.base))
    e.append(ell(300, 376, 26, 8, t.lt2, opacity=.9))
    e.append(rect(262, 226, 15, 180, 7, "#ffffff", opacity=.32))
    return svg("秦小建严选 · 尿素护手霜", e)


def p22(t):
    """山茶花香皂：皂体 + 顶面亮面 + 山茶花 + 泡沫。"""
    e = [shadow(300, 518, 142, 24)]
    e.append(rect(168, 306, 264, 164, 62, t.base, t.st, 5))
    e.append(rect(188, 320, 224, 116, 52, t.lt, opacity=.9))
    e.append(path("M188 440 q112 30 224 0 v14 q-112 30 -224 0 Z", fill=t.dk, opacity=.3))
    e.append(petals(300, 378, 30, 22, "#ff9fb4", 5, rotate=12, opacity=.95))
    e.append(circ(300, 378, 15, GOLD))
    e.append(leaf(238, 366, 54, 22, "#6aa63f", rotate=-24))
    e.append(circ(424, 274, 22, "#ffffff", opacity=.85))
    e.append(circ(452, 306, 13, "#ffffff", opacity=.75))
    e.append(circ(404, 244, 10, "#ffffff", opacity=.7))
    e.append(hl(238, 330, 40, 16, -8, .45))
    return svg("秦小建严选 · 山茶花香皂", e)


def p23(t):
    """卫龙大面筋：立式零食袋 + 透明窗 + 波浪辣条 + 辣椒。"""
    e = [shadow(300, 518, 148, 26)]
    e.append(path("M184 502 V232 Q184 210 206 210 H394 Q416 210 416 232 V502 Z",
                  fill=t.base, stroke=t.st, sw=6))
    e.append(rect(210, 262, 180, 168, 18, "#fff4dd", opacity=.95))
    for y in (300, 344, 388):
        e.append(path("M222 %d q22 -18 45 0 q22 18 45 0 q22 -18 45 0" % y,
                      stroke="#c3331f", sw=15, opacity=.95))
    e.append(rect(176, 174, 248, 46, 12, t.lt, t.st, 4))
    e.append(path("M190 190 H410", stroke=t.st, sw=3, dash="12 10", opacity=.55))
    e.append(path("M258 470 C282 448 330 450 352 472 C330 494 282 496 258 470 Z", fill="#ff6a4d"))
    e.append(path("M258 470 q-14 -4 -20 -16", stroke="#3f8f4f", sw=7))
    for x, y in ((276, 462), (300, 456), (326, 460), (348, 466)):
        e.append(ell(x, y, 4, 6, "#fdf3e4", rotate=20))
    e.append(hl(214, 264, 24, 54, -8, .3))
    return svg("秦小建严选 · 卫龙大面筋", e)


def p24(t):
    """海盐苏打饼干：靠着一块圆饼 + 叠放三块 + 碎屑。"""
    e = [shadow(300, 518, 152, 26)]
    e.append(circ(398, 300, 104, t.lt, t.st, 5))
    e.append(circ(398, 300, 104, "none", t.dk, 3, dash="8 10", opacity=.45))
    for dx, dy in ((-44, -30), (0, -48), (44, -30), (-30, 20), (30, 20), (0, 56)):
        e.append(circ(398 + dx, 300 + dy, 8, t.dk, opacity=.55))
    for cy in (452, 408, 364):
        e.append(ell(270, cy + 12, 118, 38, t.dk, t.st, 4))
        e.append(ell(270, cy, 118, 38, t.base, t.st, 4))
        for dx, dy in ((-58, -4), (-20, -14), (20, -14), (58, -4), (-40, 10), (0, 12), (40, 10)):
            e.append(ell(270 + dx, cy + dy, 6, 4, t.dk, opacity=.5))
    for x, y in ((170, 494), (216, 502), (352, 500), (420, 486), (136, 470)):
        e.append(circ(x, y, 4, t.dk, opacity=.5))
    e.append(hl(238, 348, 54, 10, -4, .35))
    return svg("秦小建严选 · 海盐苏打饼干", e)


def p25(t):
    """冰镇酸梅汤：玻璃瓶 + 瓶盖 + 标签 + 冰珠。"""
    e = [shadow(300, 518, 132, 24)]
    e.append(rect(266, 132, 68, 46, 10, GOLD, GOLD_DK, 4))
    for i in range(5):
        e.append(path("M%s 140 v30" % R(276 + i * 12), stroke=GOLD_DK, sw=2.5, opacity=.5))
    e.append(rect(278, 176, 44, 62, 10, t.base, t.st, 4))
    e.append(path("M278 236 C278 254 214 270 214 346 V478 C214 500 246 508 300 508 "
                  "C354 508 386 500 386 478 V346 C386 270 322 254 322 236 Z",
                  fill=t.base, stroke=t.st, sw=6))
    e.append(ell(266, 300, 12, 22, "#ffffff", opacity=.28, rotate=16))
    e.append(ell(340, 330, 10, 18, "#ffffff", opacity=.22, rotate=-14))
    e.append(rect(214, 356, 172, 84, 0, CREAM))
    e.append(rect(214, 356, 172, 8, 0, t.dk, opacity=.25))
    e.append(circ(258, 398, 24, t.base))
    e.append(leaf(258, 374, 34, 14, "#6aa63f", rotate=-20))
    e.append(ell(320, 392, 34, 8, t.dk, opacity=.25))
    e.append(ell(320, 402, 26, 7, t.dk, opacity=.18))
    e.append(circ(230, 470, 9, "#ffffff", opacity=.5))
    e.append(circ(370, 452, 7, "#ffffff", opacity=.42))
    return svg("秦小建严选 · 冰镇酸梅汤", e)


# ================================================================ 吉祥物
def mascot_dapang(t):
    """大胖：宽、憨、小眼睛、围裙。"""
    e = [shadow(300, 526, 198, 30, ".14")]
    e.append(ell(232, 492, 58, 32, t.dk, t.st, 5))
    e.append(ell(368, 492, 58, 32, t.dk, t.st, 5))
    e.append(ell(300, 372, 170, 144, t.base, t.st, 6))
    e.append(path("M228 312 H372 L390 470 Q300 500 210 470 Z", fill=CREAM, stroke=t.st, sw=5))
    e.append(rect(160, 424, 66, 16, 8, CREAM, t.st, 3))
    e.append(rect(374, 424, 66, 16, 8, CREAM, t.st, 3))
    e.append(rect(258, 386, 84, 62, 16, "#f7dcc9"))
    e.append(ell(140, 376, 46, 64, t.base, t.st, 5, rotate=-14))
    e.append(ell(460, 376, 46, 64, t.base, t.st, 5, rotate=14))
    e.append(circ(124, 432, 30, t.dk, t.st, 4))
    e.append(circ(476, 432, 30, t.dk, t.st, 4))
    # 耳朵（在脑袋后面）
    for ex in (178, 422):
        e.append(circ(ex, 138, 54, t.dk, t.st, 5))
        e.append(circ(ex, 138, 28, t.pale))
    e.append(circ(300, 210, 136, t.base, t.st, 6))
    e.append(plush_face(300, 210, 136, t, "dapang"))
    e.append(hl(238, 142, 34, 20, -32, .42))
    return svg("秦小建严选 · 吉祥物 大胖", e)


def mascot_xiaopang(t):
    """小胖：圆、活泼、举着手、戴棒球帽。"""
    e = [shadow(300, 526, 190, 30, ".14")]
    e.append(ell(244, 496, 54, 30, t.dk, t.st, 5))
    e.append(ell(356, 496, 54, 30, t.dk, t.st, 5))
    e.append(ell(300, 380, 156, 140, t.base, t.st, 6))
    e.append(path("M232 336 Q300 360 368 336 L362 362 Q300 386 238 362 Z", fill=t.accent, opacity=.9))
    e.append(ell(154, 392, 42, 58, t.base, t.st, 5, rotate=-16))
    e.append(circ(138, 444, 27, t.dk, t.st, 4))
    e.append(rect(430, 216, 44, 130, 22, t.base, t.st, 5, rotate=24, cx=452, cy=281))
    e.append(circ(482, 200, 34, t.dk, t.st, 4))
    for i in range(3):
        e.append(circ(472 + i * 12, 172 + abs(i - 1) * 8, 10, t.dk, t.st, 3))
    e.append(circ(300, 232, 126, t.base, t.st, 6))
    e.append(plush_face(300, 232, 126, t, "xiaopang"))
    # 棒球帽：帽顶（只盖额头）+ 正面帽檐
    e.append(path("M300 96 A120 120 0 0 1 420 190 L180 190 A120 120 0 0 1 300 96 Z",
                  fill=t.accent, stroke=GOLD_DK, sw=5))
    e.append(path("M180 190 Q300 210 420 190 L420 202 Q300 224 180 202 Z", fill=GOLD_DK))
    e.append(path("M300 96 V190", stroke=GOLD_DK, sw=3, opacity=.28))
    e.append(circ(300, 96, 11, GOLD_DK))
    e.append(hl(326, 126, 40, 17, -8, .4))
    return svg("秦小建严选 · 吉祥物 小胖", e)


def mascot_sanpang(t):
    """三胖：瘦一点、圆眼镜、抱着一袋零食。"""
    e = [shadow(300, 526, 176, 30, ".14")]
    e.append(ell(252, 498, 48, 28, t.dk, t.st, 5))
    e.append(ell(348, 498, 48, 28, t.dk, t.st, 5))
    e.append(ell(300, 384, 132, 140, t.base, t.st, 6))
    # 先从袋口探出来的零食（后被袋身盖住下半截）
    e.append(rect(252, 288, 16, 72, 8, "#f5dfae", GOLD_DK, 3, rotate=-10, cx=260, cy=324))
    e.append(rect(300, 280, 16, 80, 8, "#f8e7c4", GOLD_DK, 3, rotate=3, cx=308, cy=320))
    e.append(rect(342, 292, 16, 68, 8, "#e8503a", GOLD_DK, 3, rotate=14, cx=350, cy=326))
    # 立式零食袋
    e.append(path("M222 358 H378 Q386 358 386 370 V500 Q386 512 372 512 H228 Q214 512 214 500 V370 Q214 358 222 358 Z",
                  fill=GOLD, stroke=GOLD_DK, sw=5, transform="rotate(-5 300 435)"))
    e.append(path("M222 358 H378", stroke=lighten(GOLD, .38), sw=6, transform="rotate(-5 300 435)"))
    # 红色标签带 + 简笔小脸
    e.append(rect(226, 400, 148, 46, 10, "#e8503a", rotate=-5, cx=300, cy=431))
    e.append(circ(300, 423, 26, CREAM))
    e.append(circ(292, 417, 4, INK))
    e.append(circ(308, 417, 4, INK))
    e.append(path("M288 429 q12 9 24 0", stroke=INK, sw=3.5))
    e.append(rect(196, 380, 44, 132, 22, t.base, t.st, 5, rotate=-28, cx=218, cy=446))
    e.append(rect(360, 380, 44, 132, 22, t.base, t.st, 5, rotate=28, cx=382, cy=446))
    e.append(circ(236, 452, 28, t.dk, t.st, 4))
    e.append(circ(364, 452, 28, t.dk, t.st, 4))
    for ex in (186, 414):
        e.append(circ(ex, 188, 42, t.dk, t.st, 4))
        e.append(circ(ex, 188, 22, t.pale))
    e.append(circ(300, 228, 118, t.base, t.st, 6))
    e.append(plush_face(300, 228, 118, t, "sanpang"))
    e.append(hl(238, 158, 40, 22, -30, .42))
    return svg("秦小建严选 · 吉祥物 三胖", e)


# ================================================================ 资产清单
# (文件名, 生成函数, 主色)  —— 文件名必须与数据库 product.image 字段完全一致
PRODUCT_ART = [
    ("p01-dapang.svg", p01, "#ff6b2c"),      # 品牌橙
    ("p02-xiaopang.svg", p02, "#ffab34"),    # 橙 → 金
    ("p03-sanpang.svg", p03, "#2f8f6a"),     # 绿提亮
    ("p04-bag.svg", p04, GREEN),             # 品牌绿
    ("p05-tote.svg", p05, "#ef5f45"),        # 橙偏红
    ("p06-blindbox.svg", p06, GOLD),         # 品牌金
    ("p07-chicken.svg", p07, "#d9482f"),     # 礼盒红
    ("p08-rice.svg", p08, "#2a7d5a"),        # 稻绿
    ("p09-hawthorn.svg", p09, "#c9402e"),    # 山楂红
    ("p10-tea.svg", p10, GREEN),             # 茶绿
    ("p11-hulatang.svg", p11, "#c47a2c"),    # 汤棕
    ("p12-peanut.svg", p12, "#d9a24a"),      # 花生金
    ("p13-yam.svg", p13, "#bb8a5b"),         # 山药陶土
    ("p14-bread.svg", p14, "#c98a4b"),       # 面包皮
    ("p15-braise.svg", p15, "#8f4a2c"),      # 卤味棕
    ("p16-grape.svg", p16, "#a7c94a"),       # 青提绿
    ("p17-milk.svg", p17, "#2f8f6a"),        # 奶盒绿
    ("p18-gloves.svg", p18, "#2f9d8f"),      # 手套青
    ("p19-detergent.svg", p19, "#2f8f96"),   # 凝珠青
    ("p20-towel.svg", p20, "#3f93c2"),       # 毛巾蓝
    ("p21-handcream.svg", p21, "#ef6f8e"),   # 护手霜粉
    ("p22-soap.svg", p22, "#f0b9c6"),        # 香皂粉
    ("p23-latiao.svg", p23, "#e04a34"),      # 辣条红
    ("p24-biscuit.svg", p24, "#d9a94e"),     # 饼干金
    ("p25-drink.svg", p25, "#7b3550"),       # 酸梅紫
]

MASCOT_ART = [
    ("dapang.svg", mascot_dapang, ORANGE, GOLD),
    ("xiaopang.svg", mascot_xiaopang, GOLD, ORANGE),
    ("sanpang.svg", mascot_sanpang, GREEN, GOLD),
]


def render_all():
    """生成全部 28 个 SVG（幂等：存在即覆盖）。"""
    PRODUCT_DIR.mkdir(parents=True, exist_ok=True)
    MASCOT_DIR.mkdir(parents=True, exist_ok=True)
    written = []
    for fname, fn, base in PRODUCT_ART:
        target = PRODUCT_DIR / fname
        target.write_text(fn(Tone(base)), encoding="utf-8", newline="\n")
        written.append(target)
    for fname, fn, base, accent in MASCOT_ART:
        target = MASCOT_DIR / fname
        target.write_text(fn(Tone(base, accent)), encoding="utf-8", newline="\n")
        written.append(target)
    return written


def self_check(written):
    """结构自检：能被 XML 解析器读通、viewBox 正确、没有外链与位图。"""
    bad = []
    for p in written:
        text = p.read_text(encoding="utf-8")
        local = text.replace("http://www.w3.org/2000/svg", "")
        try:
            ET.fromstring(text)
        except ET.ParseError as exc:
            bad.append("%s (%s)" % (p.name, exc))
            continue
        if ((not text.startswith("<?xml"))
                or "</svg>" not in text
                or 'viewBox="0 0 600 600"' not in text
                or "http://" in local
                or "https://" in local
                or "<image" in text):
            bad.append(p.name)
    return bad


def main():
    written = render_all()
    bad = self_check(written)
    total = sum(p.stat().st_size for p in written)
    print("秦小建严选 · SVG 资产生成完毕")
    print("  商品图 : %d 张 -> %s" % (len(PRODUCT_ART), PRODUCT_DIR))
    print("  吉祥物 : %d 张 -> %s" % (len(MASCOT_ART), MASCOT_DIR))
    print("  合计   : %d 个文件, %.1f KB" % (len(written), total / 1024.0))
    if bad:
        print("  [失败] 结构异常: %s" % ", ".join(bad))
        return 1
    print("  自检   : XML 头尾完整 / viewBox 600x600 / 无外部引用 / 无位图")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())