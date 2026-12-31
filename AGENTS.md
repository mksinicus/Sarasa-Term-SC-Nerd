# AGENTS.md

## Project

Sarasa Term SC Nerd fork（Symbolless 主字体 + Symbols 回退字体；含 Term SC 与 Term Slab SC 两个变体）。

## Release packaging

- 发 release 时每个变体只打包 **7z**，不打 `tar.gz`（2026-12-31 定）。
- 每个 7z 包同时包含该变体的 Symbolless 与 Symbols 字体。

## Conventions

- 只做 SC 与 Term Slab SC，不添加其他地区变体。
- 本地 Python 用 uv 管理。

## 本地环境（uv + fontforge）

- `pyproject.toml` / `uv.lock` 管纯 Python 依赖（fonttools），`uv run python` 用项目 `.venv`。
- fontforge、psMat 是系统库自带的 Python 绑定，不在 PyPI，无法 `uv add`。
- 本机（2026-12-31）：`scripts/build.nu` 顶部 `const FONTFORGE_SITE` 写着 Nix 的
  site-packages 路径；`main` 里若该路径存在就设 `$env.PYTHONPATH`，随后所有
  `uv run python ...` 都能 import fontforge/psMat（CPython 3.14.11 venv）。
  直接 `nu scripts/build.nu` 即可，无需外部包装。
- 系统依赖缺失时停下来告诉师父，不要自己找脏修法。
