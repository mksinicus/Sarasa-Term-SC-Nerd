#!/usr/bin/env nu

# Build the Sarasa variants ("Sarasa Term SC" and "Sarasa Term Slab SC") as
# pairs of fonts meant to be used together via font fallback:
#
#   - "<family> Nerd Symbolless": the 10 Sarasa weights with only the
#     non-glyph Nerd Font modifications (naming, normalized vertical
#     metrics, panose, isFixedPitch, hdmx). No symbol glyphs are added,
#     so it stays below the sfnt 65535-glyph limit.
#   - "<family> Nerd Symbols": one font holding the Nerd Font symbol
#     glyphs, scaled with the same metrics as Sarasa. Put it into the
#     fallback list (e.g. WezTerm font fallback).
#
# Usage: nu scripts/build.nu   (run from the repository root)

const VARIANTS = [
  { sarasa_dir: "sarasa", family: "Sarasa Term SC", out_dir: "sarasa-nerd" }
  { sarasa_dir: "sarasa-slab", family: "Sarasa Term Slab SC", out_dir: "sarasa-nerd-slab" }
]

# Local machine: fontforge/psMat are system library bindings, not on PyPI.
# If this Nix store site-packages exists, put it on PYTHONPATH for `uv run python`.
const FONTFORGE_SITE = "/nix/store/jzl0n1h8szy9zlbj4jw2v400zcc2xsms-fontforge-20251009/lib/python3.14/site-packages"

type Ctx = record<root: string, script_dir: string, patcher: path, sarasa_dir: path, base_dir: path, symbols_dir: path, template_dir: path, base_family: string, symbols_family: string, base_compact: string, symbols_compact: string, archive_compact: string>

# "Sarasa Term Slab SC" -> "SarasaTermSlabSC"
def compact-of [family: string]: nothing -> string {
  $family | str replace --all " " ""
}

def --wrapped uv-python [...args]: nothing -> nothing {
  try {
    ^uv run --quiet python ...$args
  } catch {
    error make {msg: $"uv run python failed: ($args | str join ' ')"}
  }
}

def setup-context [
  sarasa_ttf_dir: path
  family: string
  out_dir: path
]: nothing -> Ctx {
  let root = ($env.PWD | path expand)
  if not (($root | path join "scripts" "font-patcher") | path exists) {
    error make {msg: $"run build.nu from the repository root \(PWD: ($root)\)"}
  }

  let script_dir = ($env.FILE_PWD | path expand)
  let sarasa_dir = ($sarasa_ttf_dir | path expand)
  let out = ($out_dir | path expand)
  let base_family = $"($family) Nerd Symbolless"
  let symbols_family = $"($family) Nerd Symbols"

  {
    root: $root
    script_dir: $script_dir
    patcher: ($root | path join "font-patcher")
    sarasa_dir: $sarasa_dir
    base_dir: ($out | path join "base")
    symbols_dir: ($out | path join "symbols")
    template_dir: ($out | path join "template")
    base_family: $base_family
    symbols_family: $symbols_family
    base_compact: (compact-of $base_family)
    symbols_compact: (compact-of $symbols_family)
    archive_compact: (compact-of $"($family) Nerd")
  }
}

def prepare-dirs [ctx: Ctx]: nothing -> nothing {
  mkdir $ctx.base_dir $ctx.symbols_dir $ctx.template_dir
  # The patcher resolves its helper scripts (bin/scripts/name_parser) and
  # default glyph dir relative to its own location, so run a copy at the
  # repository root.
  cp ($ctx.script_dir | path join "font-patcher") $ctx.patcher
}

# 1. Symbolless base fonts: only the non-glyph modifications
def build-symbolless [ctx: Ctx]: nothing -> list<path> {
  for file in (glob ($ctx.sarasa_dir | path join "*.ttf") | sort) {
    print $"processing ($file)"
    uv-python $ctx.patcher --quiet --adjust-line-height --careful --sarasa-family $ctx.base_family --sarasa-symbolless --outputdir $ctx.base_dir $file
  }
  glob ($ctx.base_dir | path join $"($ctx.base_compact)-*.ttf") | sort
}

# 2. Symbols supplement font, built from a stripped template that keeps
#    the Sarasa metrics (em / line height / cell width), so the symbols
#    are scaled exactly as when patching Sarasa itself.
def build-symbols [ctx: Ctx]: nothing -> path {
  let template = ($ctx.template_dir | path join $"($ctx.symbols_compact)-Regular.ttf")
  uv-python ($ctx.script_dir | path join "make-symbols-template.py") ($ctx.base_dir | path join $"($ctx.base_compact)-Regular.ttf") $template
  uv-python $ctx.patcher --quiet --adjust-line-height --careful --complete --sarasa-family $ctx.symbols_family --outputdir $ctx.symbols_dir $template

  # Drop codepoints that the source Sarasa already has; those would have
  # been skipped by --careful when patching Sarasa, so the supplement
  # contains exactly the glyphs that would have been added.
  let symbols_file = ($ctx.symbols_dir | path join $"($ctx.symbols_compact)-Regular.ttf")
  let symbols_tmp = ($ctx.symbols_dir | path join $".($ctx.symbols_compact)-Regular.ttf")
  let source_regular = (glob ($ctx.sarasa_dir | path join "*-Regular.ttf") | first)
  uv-python ($ctx.script_dir | path join "filter-symbols.py") $symbols_file $source_regular $symbols_tmp
  mv --force $symbols_tmp $symbols_file
  $symbols_file
}

def make-ttc [ctx: Ctx, base_ttfs: list<path>]: nothing -> path {
  let ttc = ($ctx.base_dir | path join $"($ctx.base_compact).ttc")
  uv-python ($ctx.script_dir | path join "otf2otc.py") -o $ttc ...$base_ttfs
  $ttc
}

# 3. Package: each archive holds one complete set (Symbolless + Symbols)
def make-archives [ctx: Ctx, base_ttfs: list<path>, ttc: path, symbols_file: path]: nothing -> nothing {
  let staging = (mktemp -d)
  cp ...$base_ttfs $ttc $symbols_file $staging
  let base_names = ($base_ttfs | each {|f| $f | path basename })
  let ttf_7z = ($ctx.base_dir | path join $"($ctx.archive_compact).ttf.7z")
  let ttc_7z = ($ctx.base_dir | path join $"($ctx.archive_compact).ttc.7z")
  do {
    cd $staging
    ^7zr a -mx9 $ttf_7z ...$base_names $"($ctx.symbols_compact)-Regular.ttf"
    ^7zr a -mx9 $ttc_7z $"($ctx.base_compact).ttc" $"($ctx.symbols_compact)-Regular.ttf"
  }
  rm --recursive --force $staging
}

def main []: nothing -> nothing {
  if ($FONTFORGE_SITE | path exists) {
    $env.PYTHONPATH = $FONTFORGE_SITE
  }

  for variant in $VARIANTS {
    let ctx = (setup-context $variant.sarasa_dir $variant.family $variant.out_dir)
    prepare-dirs $ctx
    let base_ttfs = (build-symbolless $ctx)
    let symbols_file = (build-symbols $ctx)
    let ttc = (make-ttc $ctx $base_ttfs)
    make-archives $ctx $base_ttfs $ttc $symbols_file
  }
}
