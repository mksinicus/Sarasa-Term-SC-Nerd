#!/usr/bin/env python3
"""Create a minimal template font for building the Symbols supplement.

Takes a base font that has the Sarasa metrics (e.g. a built Symbolless
Regular) and keeps only the ASCII range, so that font-patcher derives the
same font dimensions (em, line height, cell width) as it would when
patching Sarasa itself.

Usage: make-symbols-template.py <base-regular.ttf> <out-template.ttf>
"""
import sys
import re

from fontTools import subset

src, out = sys.argv[1], sys.argv[2]
opts = subset.Options()
opts.layout_features = ["*"]
opts.name_IDs = ["*"]
opts.name_languages = ["*"]
opts.notdef_outline = True
opts.glyph_names = True
font = subset.load_font(src, opts)
subsetter = subset.Subsetter(options=opts)
subsetter.populate(unicodes=list(range(0x0020, 0x0180)))
subsetter.subset(font)
# The patcher appends its own ";Nerds <version>" to the version string;
# drop the base font's one so it does not appear twice.
for rec in font["name"].names:
    if rec.nameID == 5:
        rec.string = re.sub(r";Nerds [^;]*", "", rec.toUnicode()).encode(rec.getEncoding())
subset.save_font(font, out, opts)
print("template written:", out)
