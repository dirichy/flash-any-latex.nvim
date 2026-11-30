# flash-any-latex.nvim

[简体中文](README.zh-CN.md)

Search Unicode math symbols using familiar LaTeX command names in
[flash-any.nvim](https://github.com/dirichy/flash-any.nvim).
Type `alpha` or `\alpha` to match α; mix commands with literal text in one query.

## Install

Requires Neovim 0.11+, flash.nvim, flash-any.nvim and a C compiler for the core.
This source needs no TeX installation, download hook or compilation step.
Install with lazy.nvim:

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  build = "lua/flash-any/compiler.lua",
  dependencies = {
    "folke/flash.nvim",
    "dirichy/flash-any-latex.nvim",
  },
  opts = { sources = { "latex" } },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
  },
}
```

Load this plugin before flash-any's setup. With other managers, put all three
plugins on runtimepath and call:

```lua
require("flash-any").setup({ sources = { "latex" } })
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash-any").jump() end)
```

## Use

Press `s`, type a query, then choose a label. Keep the keyboard in English.

| Buffer text | Query |
| --- | --- |
| α | `alpha` or `\alpha` |
| γ / Γ | `gamma` / `Gamma` |
| ≤ / ≠ / ∅ | `leq` / `neq` / `emptyset` |
| ∑ / ∫ / ∞ | `sum` / `int` / `infty` |
| α + β → ∞ | `alpha + beta to infty` |
| α + β → ∞ | `\alpha + \beta \to \infty` |

239 symbols and 259 command names cover Greek letters and variants, arithmetic,
relations, sets, logic, arrows, large operators, calculus, delimiters and common
letterlike symbols. See the [complete command table](lua/flash-any/tables/latex.tsv).
Aliases include `le`/`leq`, `ne`/`neq`, `to`/`rightarrow`, and `emptyset`/`varnothing`.

The default matcher is `full_code`: complete each command before continuing to
another symbol or literal character. While typing the last command, its prefix can
still preview candidates. Names are case sensitive even with `ignorecase` or
`smartcase`; `gamma` matches γ and `Gamma` matches Γ. ASCII literals follow the
core's normal case settings.

Traditional LaTeX variants are distinguished: `epsilon` → ϵ, `varepsilon` → ε,
`phi` → ϕ and `varphi` → φ. Fonts may render these differently. `emptyset` and
`varnothing` both match ∅ because Unicode does not encode their font difference.

These are explicit symbol mappings, not a TeX parser. Macros with arguments such
as `\frac{a}{b}`, `\sqrt{x}`, accents, arbitrary `\mathbb{R}`, spacing, and TeX
layout are unsupported. `surd` matches √. Styled mathematical alphabets and
unlisted symbols are outside this release. Unicode text remains available through
literal matching. Matching does not cross lines or normalize Unicode, and an
accented grapheme is not matched as its unaccented base symbol.

There are no source-specific options. Core options remain available, for example
`{ name = "latex", matcher = "prefix" }` allows command abbreviations, with more
ambiguous matches. Other core modes are `full_code` (default), `initial` and
`letter`; `letter` follows case settings and can conflate Greek command names.
See the [core source reference](https://github.com/dirichy/flash-any.nvim/blob/main/docs/sources.md).
To combine sources, use e.g. `sources = { "latin", "latex" }`.

`search()` and optional `char = true` use the same table; character mode consumes
one input key, so `fa` includes commands beginning with a. Use `jump()` or
`search()` for full command names.

## Demo and development

![LaTeX math symbols](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.gif)

[MP4](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.mp4) · [Verification report](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table-verification.json)

Local setup, tests and recording commands are documented in [maintenance](docs/maintenance.md).

## License

Code and the independently maintained mapping table: [MIT](LICENSE).
[Provenance and mapping conventions](THIRD_PARTY.md).
