# flash-any-latex.nvim

[简体中文](README.zh-CN.md)

Search Unicode math symbols using familiar LaTeX command names in
[flash-any.nvim](https://github.com/dirichy/flash-any.nvim).
Type `alpha` to match α; mix commands with literal text in one query.

![LaTeX math symbols](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.gif)

[MP4](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.mp4) · [Verification report](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table-verification.json)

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

The optional `build` hook compiles during installation and updates; setup also
compiles automatically when needed.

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
| α | `alpha` |
| γ / Γ | `gamma` / `Gamma` |
| ≤ / ≠ / ∅ | `leq` / `neq` / `emptyset` |
| ∑ / ∫ / ∞ | `sum` / `int` / `infty` |
| α + β → ∞ | `alpha + beta to infty` |

239 symbols and 259 command names cover Greek letters and variants, arithmetic,
relations, sets, logic, arrows, large operators, calculus, delimiters and common
letterlike symbols. See the [complete command table](lua/flash-any/tables/latex.tsv).
Aliases include `le`/`leq`, `ne`/`neq`, `to`/`rightarrow`, and `emptyset`/`varnothing`.

The default matcher is `letter`: complete each command before continuing to another
symbol or literal character. The last command's prefix can still preview candidates.
All command names follow Neovim's `ignorecase` and `smartcase`, including arrows:

| Options | Query | Matches |
| --- | --- | --- |
| `noignorecase` | `gamma` / `Gamma` | γ / Γ respectively |
| `ignorecase` | `gamma` | γ and Γ |
| `ignorecase` | `rightarrow` | → and ⇒ |
| `ignorecase smartcase` | `Rightarrow` | ⇒ only |

Enable both options for forgiving lowercase input and precise uppercase commands:

```lua
vim.opt.ignorecase = true
vim.opt.smartcase = true
```

Option changes take effect on the next search without rebuilding. The uppercase
check applies to the whole query: `gamma Rightarrow` is case sensitive throughout.
These options compare ASCII command names; they do not case-fold literal Greek Unicode input.

Traditional LaTeX variants are distinguished: `epsilon` → ϵ, `varepsilon` → ε,
`phi` → ϕ and `varphi` → φ. Fonts may render these differently. `emptyset` and
`varnothing` both match ∅ because Unicode does not encode their font difference.

These are explicit symbol mappings, not a TeX parser. Macros with arguments such
as `\frac{a}{b}`, `\sqrt{x}`, accents, arbitrary `\mathbb{R}`, spacing, and TeX
layout are unsupported. `surd` matches √. Styled mathematical alphabets and
unlisted symbols are outside this release. Unicode text remains available through
literal matching. Matching does not cross lines or normalize Unicode, and an
accented grapheme is consumed as a whole: `alpha` also matches `ά`.

## Configuration

`backslash` is a string option, defaulting to `"none"`:

| Value | Accepted symbol input |
| --- | --- |
| `"none"` (default) | `alpha` |
| `"required"` | `\alpha` |
| `"optional"` | `alpha` and `\alpha` |

For example, accept both input forms with a named source:

```lua
require("flash-any").setup({
  sources = { { name = "latex", backslash = "optional" } },
})
```

Use `backslash = "required"` for backslash-only commands, or `"none"` for bare names.
The presets share the same TSV and apply only during dictionary building. All
presets follow the same `ignorecase` / `smartcase` rules. They also combine with
core matcher overrides; no source-specific combination restrictions apply.

Core options remain available, for example
`{ name = "latex", matcher = "prefix" }` allows command abbreviations, with more
ambiguous matches. The default is `letter`; `full_code` gives strictly case-sensitive command names,
`initial` allows the first letter or full command, and `prefix` accepts any nonempty
prefix. The last two modes also compare command names case sensitively.
See the [core source reference](https://github.com/dirichy/flash-any.nvim/blob/main/docs/sources.md).
To combine sources, use e.g. `sources = { "latin", "latex" }`.

`search()` and optional `char = true` use the same table; character mode consumes
one input key, so `fa` includes commands beginning with a. Use `jump()` or
`search()` for full command names.

### Custom converter

The presets cover ordinary backslash preferences. For custom transformations, use
a file converter. This minimal example adds a backslash, equivalent to `"required"`;
adapt it for your own rules. Save it as `latex-converter.lua` in your Neovim
configuration directory (`vim.fn.stdpath("config")`):

```lua
-- latex-converter.lua
return function(codes)
  for i, code in ipairs(codes) do
    codes[i] = "\\" .. code
  end
  return codes
end
```

Load this plugin before setup, and replace your setup configuration with this file
source instead of `"latex"` (call setup only once):

```lua
require("flash-any").setup({
  sources = {
    {
      file = assert(vim.api.nvim_get_runtime_file("lua/flash-any/tables/latex.tsv", false)[1]),
      matcher = "letter",
      converter = vim.fn.stdpath("config") .. "/latex-converter.lua",
    },
  },
})
```

This configuration accepts `\alpha` and `\Gamma`, with the same `ignorecase` /
`smartcase` behavior. Bare command names are replaced by the converter.

## More

- [flash-any configuration](https://github.com/dirichy/flash-any.nvim/blob/main/README.md)
- [Updating the table and recording demos](docs/maintenance.md)

## License

Code and the independently maintained mapping table: [MIT](LICENSE).
[Provenance and mapping conventions](THIRD_PARTY.md).
