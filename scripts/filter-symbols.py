#!/usr/bin/env python3
"""Remove codepoints that already exist in the source Sarasa font from the
patched Symbols font.  Patcher's --careful would have skipped those when
patching Sarasa itself, so the remaining glyphs are exactly what the patched
font would have added.

Usage: filter-symbols.py <patched-symbols.ttf> <source-sarasa-regular.ttf> <out.ttf>
"""
import sys

from fontTools import subset
from fontTools.ttLib import TTFont

sym_path, src_path, out = sys.argv[1], sys.argv[2], sys.argv[3]
base_cmap = set(TTFont(src_path).getBestCmap())
sym = TTFont(sym_path)
sym_cmap = set(sym.getBestCmap())
sym.close()
keep = sorted(sym_cmap - base_cmap)
print("symbols cmap:", len(sym_cmap), "source cmap:", len(base_cmap), "keep:", len(keep))

opts = subset.Options()
opts.layout_features = ["*"]
opts.name_IDs = ["*"]
opts.name_languages = ["*"]
opts.notdef_outline = True
opts.glyph_names = True
font = subset.load_font(sym_path, opts)
subsetter = subset.Subsetter(options=opts)
subsetter.populate(unicodes=keep)
subsetter.subset(font)
subset.save_font(font, out, opts)
print("written:", out)
