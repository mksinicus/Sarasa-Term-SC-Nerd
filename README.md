# `Sarasa Term SC Nerd` 字体

## 关于

`Sarasa Term SC Nerd` 字体是以 [Sarasa Term
SC](https://github.com/be5invis/Sarasa-Gothic)字体为基础，修改了[Nerd
fonts](https://github.com/ryanoasis/nerd-fonts)字体补丁程序，然后用该程序将`Nerd
fonts`的改动应用到`Sarasa Term SC`，再经过一些后处理。该字体特别适合
**简体中文**用户在**终端**或者**代码编辑器**中使用。

本 fork 起产物拆成一对字体：`Nerd Symbolless`（Sarasa 本体）与 `Nerd Symbols`
（Nerd Fonts 符号），配合字体回退一起使用，见下文「Symbolless 与 Symbols」。

上游版本：

- Sarasa Term SC：1.0.44
- Nerd Font: 3.5.1
- Font Patcher: 4.27.2

## Fork 说明

本仓库 fork 自 [laishulu/Sarasa-Term-SC-Nerd](https://github.com/laishulu/Sarasa-Term-SC-Nerd)。

从 fork 起的改动：

- 更新到 Sarasa-Gothic 1.0.44 与 Nerd Fonts 3.5.1（Font Patcher 4.27.2）。
- 不再把符号合并进 Sarasa 本体，也不再为 65535 的 glyph 硬顶裁减 material design
  图标：产物改为 `Symbolless`（10 字重，只含非字形改动）+ `Symbols`（完整 Nerd
  Fonts 符号，单个 Regular），用字体回退配合。
- 新增上游没有的 Slab 变体（`Sarasa Term Slab SC`）。
- `scripts/font-patcher` 增加 `--sarasa-family` / `--sarasa-symbolless`；
  `scripts/build.nu`（Nushell 重写，Python 依赖用 uv 管理）取代上游的 bash
  `scripts/build`；不再使用上游的 GitHub Actions release workflow。
- 只发布 7z 压缩包，不再打包 tar.gz。

## 字体效果

- 文字效果：以 Regular 样式为例

  ![文字效果](screenshots/character.png)
- 图标效果：Starship 图标

  ![图标效果](screenshots/nerd.jpg)
- 对齐效果：终端里 emacs/org-mode 中的表格对齐

  ![对齐效果](screenshots/align.png)

## 特性

- `Sarasa Term SC` 是极少数做到中文和英文 2:1 严格对齐的字体，特别适合用来写代
  码, 以及中英文混合的字符式表格的对齐等。而且该字体字重全面，共包含十个：
  ExtraLight, ExtraLightItalic, Light, LightItalic, Regular, Italic, SemiBold,
  SemiBoldItalic, Bold, BoldItalic.
- `Nerd fonts` 提供了很多图标字体，特别适合各种
  Shell(zsh/bash...)/Vim/NeoVim/Emacs/lsd/eza...的主题， 例如
  [`Powerline`](https://github.com/powerline/powerline)，
  [`Starship`](https://github.com/starship/starship)
- 对一些符号进行了纵向拉伸，不会出现`Powerline`条带中高低不一，无法上下对齐的情
  况。
- 原始`Sarasa Term SC`字体和本仓库的 `Sarasa Term SC Nerd Symbolless` /
  `Sarasa Term SC Nerd Symbols`（以及 Slab 变体） family 名不同，可以共存，不会产生冲突。
- 将 `OS/2` 表中的 `xAvgCharWidth` 属性进行了设置，避免了在 windows 系统下，一些
  不支持新版本 `OS/2` 表的软件中字距不正常的问题。
- 加入了`hdmx`表，解决了 windows 系统下的一些情况下无法严格对齐的问题。
- 修正了`OS/2`表中的`panose`和`post`表中的`isFixedPitch`，使得字体被系统认出是等
  宽字体。
- 不再为了 65535 的 glyph 硬顶裁减图标：符号放在独立的 `Nerd Symbols` 字体中，
  包含完整的 Nerd Fonts 符号集（包括全部 material design 图标）。

## Symbolless 与 Symbols

从 Sarasa 1.0.44 起，源字体本身的 glyph 数已经很大，把 Nerd Fonts 的符号合并进
Sarasa 本体就会超过 sfnt 格式 65535 个 glyph 的硬顶。本仓库因此把产物分成两个字体，
配合字体的回退（fallback）功能使用：

- `<Family> Nerd Symbolless`：10 个字重。只包含 Nerd 补丁对 Sarasa 本体做的改动
  （命名、垂直度量归一、panose、`post.isFixedPitch`、`hdmx` 表），不加入任何符号
  glyph。
- `<Family> Nerd Symbols`：单个字体。包含全部 Nerd Fonts 符号（含完整的 material
  design 图标），并以与 Sarasa 相同的度量（em、行高、单元格宽度）缩放定位——即
  如果把这些符号合并进 Sarasa，它们本来的样子。

使用时把 `Symbolless` 作为主字体，`Symbols` 放进回退列表。以 WezTerm 为例：

```lua
config.font = wezterm.font_with_fallback {
  { family = "Sarasa Term SC Nerd Symbolless" },
  { family = "Sarasa Term SC Nerd Symbols" },
}
```

同时提供 Slab 变体：`Sarasa Term Slab SC Nerd Symbolless` 与
`Sarasa Term Slab SC Nerd Symbols`。

文件名：

- `SarasaTermSCNerdSymbolless-<Style>.ttf`（10 个字重）或合集 `SarasaTermSCNerdSymbolless.ttc`
- `SarasaTermSCNerdSymbols-Regular.ttf`
- Slab 变体：`SarasaTermSlabSCNerdSymbolless-<Style>.ttf` / `.ttc`，
  `SarasaTermSlabSCNerdSymbols-Regular.ttf`

主字体和 Symbols 两个都要安装。Symbols 只有单个 Regular 文件（符号不随字重变化），
只作为回退字体使用。

发布资产按变体打包，每个变体 2 个 7z 包（Term SC：`SarasaTermSCNerd.ttf.7z`、
`SarasaTermSCNerd.ttc.7z`；Slab：`SarasaTermSlabSCNerd.ttf.7z`、
`SarasaTermSlabSCNerd.ttc.7z`），每个包都同时包含该变体的 Symbolless 与 Symbols，
解压后全部安装即可。

## 安装

> 下面的 brew tap 和 NUR 是上游 laishulu 的分发渠道，安装的是上游的一体版字体；
> 本 fork 的 Symbolless + Symbols 版本请从本仓库的
> [release](https://github.com/mksinicus/Sarasa-Term-SC-Nerd/releases) 下载。

- MacOS 用户可以直接通过 cask 安装：
  ```sh
  brew tap laishulu/homebrew
  brew install font-sarasa-nerd
  ```
- NixOS / Nix 用户可以通过 [NUR](https://github.com/nix-community/NUR) 安装，包在
  [laishulu/nur-packages](https://github.com/laishulu/nur-packages) 里，属性名是
  `font-sarasa-nerd`。

  在 NixOS 的 `configuration.nix` 中（已启用 NUR 的话），把它加进 `fonts.packages`：

  ```nix
  { pkgs, ... }:
  {
    nixpkgs.overlays = [ nur.overlays.default ];
    fonts.packages = [ pkgs.nur.repos.laishulu.font-sarasa-nerd ];
  }
  ```

  > `fonts.packages` 是 NixOS 23.11 之后的名字，更早的版本叫 `fonts.fonts`。

  home-manager 没有 `fonts.packages`，走 `home.packages` 并打开 fontconfig 模块：

  ```nix
  { pkgs, ... }:
  {
    nixpkgs.overlays = [ nur.overlays.default ];
    fonts.fontconfig.enable = true;
    home.packages = [ pkgs.nur.repos.laishulu.font-sarasa-nerd ];
  }
  ```

  也可以直接把它作为 flake 输入，不必经过 NUR：

  ```nix
  {
    inputs.nur-packages.url = "github:laishulu/nur-packages";

    outputs = { self, nixpkgs, nur-packages, ... }: {
      nixosConfigurations.host = nixpkgs.lib.nixosSystem {
        modules = [{
          nixpkgs.overlays = [ nur-packages.overlays.default ];
          fonts.packages = [ pkgs.font-sarasa-nerd ];
        }];
      };
    };
  }
  ```

  或者不写配置，直接装进当前 profile：

  ```sh
  nix profile install github:laishulu/nur-packages#font-sarasa-nerd
  ```

  字体装到 `$out/share/fonts/truetype`，若不是走 `fonts.packages` 而是手动装进
  profile，装完刷新一下字体缓存：

  ```sh
  fc-cache -f
  ```

- 手工下载安装：
  - 前往本仓库的 [release](https://github.com/mksinicus/Sarasa-Term-SC-Nerd/releases) 下载
  - 下载 `SarasaTermSCNerd.ttf.7z`（或 `.ttc.7z`；Slab 为 `SarasaTermSlabSCNerd.*`），
    解压后把里面的 Symbolless 与 Symbols 字体都装上
  - 每个`ttf`文件是一个字体样式，`ttc`文件是所有样式的合集。

**注意**:
本仓库只提供 Hinted 版本，不提供无字形微调（`Unhinted`）变体。

## 使用

在你的主题配置文件中，使用 `Sarasa Term SC Nerd Symbolless`，并把
`Sarasa Term SC Nerd Symbols` 加入字体回退列表（见上一节）。

## 自己生成字体

依赖：[Nushell](https://www.nushell.sh/)（`nu`）、[uv](https://docs.astral.sh/uv/)、
fontforge 及其 Python 绑定、7zip、`jq`、`wget`、`unzip`。

```sh
# Install deps (Ubuntu 示例，fontforge Python 绑定需能被 uv 环境 import)
sudo apt update && sudo apt install -y fontforge 7zip jq unzip wget

api='https://api.github.com/repos/be5invis/Sarasa-Gothic/releases/latest'

# Download Sarasa Gothic Term SC
wget -q $(curl "$api" | jq -r '.assets | map(.browser_download_url) | map(select(test("SarasaTermSC-TTF-[0-9.]+\\.7z"))) | .[0]')
7zr x SarasaTermSC-TTF-*.7z
mkdir sarasa
mv SarasaTermSC-*.ttf sarasa

# Download Sarasa Gothic Term Slab SC
wget -q $(curl "$api" | jq -r '.assets | map(.browser_download_url) | map(select(test("SarasaTermSlabSC-TTF-[0-9.]+\\.7z"))) | .[0]')
7zr x SarasaTermSlabSC-TTF-*.7z
mkdir sarasa-slab
mv SarasaTermSlabSC-*.ttf sarasa-slab

# Download Font Patcher (scripts/font-patcher is based on Nerd Fonts 3.5.1)
wget -q https://github.com/ryanoasis/nerd-fonts/raw/v3.5.1/FontPatcher.zip
unzip -o FontPatcher.zip

# Create the uv environment and build both variants
uv sync
nu scripts/build.nu
```

`scripts/build.nu` 一次构建两个变体（需在仓库根目录运行）。若 fontforge 的 Python
绑定不在 uv 解释器可见的位置，设置 `PYTHONPATH` 指向其 site-packages；
`scripts/build.nu` 顶部的 `FONTFORGE_SITE` 是给本机 Nix 环境写的例子，该路径存在
时会自动设 `PYTHONPATH`。

产物：`sarasa-nerd/base/` 下是 `SarasaTermSCNerdSymbolless-*.ttf` 和 `.ttc`，
`sarasa-nerd/symbols/` 下是 `SarasaTermSCNerdSymbols-Regular.ttf`；Slab 变体在
`sarasa-nerd-slab/` 下（`SarasaTermSlabSCNerd*`）。打包在 `base/` 下生成
`SarasaTermSCNerd.ttf.7z` / `.ttc.7z`，每个包包含 Symbolless 与 Symbols 两个字体。
