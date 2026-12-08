# -*- coding: utf-8 -*-
"""
打包提交用的 zip（Python zipfile，正确处理中文文件名 UTF-8）。
用法：python tools/package.py
"""
import os
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # pdl-mall
OUT = os.path.join(os.path.dirname(ROOT), '秦小建严选-JavaWeb作业.zip')

INCLUDE = ['README.md', 'SPEC.md', 'IDE打开说明.txt', 'pdl-mall.iml', '.idea', 'lib-provided',
           'build.sh', 'deploy.sh', 'build.bat', 'deploy.bat', 'sql', 'src', 'web', 'tools']
SKIP_DIRS = {'__pycache__', '.git', 'node_modules', '.frames-seq'}
SKIP_EXT = {'.pyc', '.log'}


def add(zf, path, arc):
    if os.path.isdir(path):
        for name in sorted(os.listdir(path)):
            if name in SKIP_DIRS:
                continue
            add(zf, os.path.join(path, name), arc + '/' + name)
    elif os.path.isfile(path):
        if os.path.splitext(path)[1].lower() in SKIP_EXT:
            return
        info = zipfile.ZipInfo.from_file(path, arc)
        info.flag_bits |= 0x800  # UTF-8 文件名
        with open(path, 'rb') as f:
            zf.writestr(info, f.read(), compress_type=zipfile.ZIP_DEFLATED)
        print('  +', arc)


def main():
    if os.path.exists(OUT):
        os.remove(OUT)
    print('打包 ->', OUT)
    with zipfile.ZipFile(OUT, 'w', zipfile.ZIP_DEFLATED) as zf:
        for item in INCLUDE:
            p = os.path.join(ROOT, item)
            if not os.path.exists(p):
                print('  ! 跳过不存在的项:', item)
                continue
            add(zf, p, item)
    size = os.path.getsize(OUT) / 1024.0 / 1024.0
    print('完成：%.2f MB' % size)
    return 0


if __name__ == '__main__':
    sys.exit(main())