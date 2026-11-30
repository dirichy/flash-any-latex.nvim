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
| ℝ / ℒ / 𝐱 | `R` / `L` / `x`, or `mathbb{R}` / `mathcal{L}` / `mathbf{x}` |
| ½ | `1/2`, `frac{1}{2}` or `frac12` |
| α + β → ∞ | `alpha + beta to infty` |

657 symbols and 677 canonical command spellings cover Greek letters and variants, arithmetic,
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

Fixed-argument commands map to one complete grapheme. The table includes:

| Commands | Arguments |
| --- | --- |
| `mathbb`, `mathbf`, `mathsf`, `mathtt` | `A–Z`, `a–z`, `0–9` |
| `mathcal`, `mathfrak`, `mathit` | `A–Z`, `a–z` |
| `frac` | The 19 Unicode precomposed fractions, e.g. `frac{1}{2}` → ½ |

Shorthand is enabled by default: `1/2` matches ½ and `1/10` matches ⅒.
Letters and digits match their styled counterparts directly: `R` matches ℝ, 𝐑,
𝖱 and the other supported styles, while `0` matches 𝟘, 𝟎, 𝟢 and 𝟶.
Use a font command to select a particular style. Shorthand follows the same
`ignorecase` / `smartcase` rules. Fractions must be listed precomposed characters;
`2/4` does not match ½ and spaces around `/` are not accepted.

By default you can keep or omit **all** braces: `mathbb{R}` / `mathbbR`,
`frac{1}{2}` / `frac12`. Mixed forms such as `frac1{2}` are not accepted.
Case options apply to command names and arguments; with `ignorecase smartcase`,
`mathbb{R}` selects ℝ, while lowercase `mathbb{r}` can match both cases.

These are explicit text mappings, without TeX rendering or arbitrary formula
expansion. ASCII symbols such as `]`, `\`, `|`, `{` and `}` are matched literally;
redundant commands such as `vert` or `lbrace` are not included.
Multi-grapheme expressions such as `sqrt{x}` or `frac{a}{b}` are not
entries; match their constituent characters. √ uses `surd`. Letter styles follow
Unicode mathematical alphabet characters, including BMP gap fillers such as ℝ and
ℎ. Actual glyphs depend on your font; this source does not check TeX package support.

Text keys are complete graphemes, not restricted to one codepoint. Matching does
not cross lines or normalize Unicode; combining marks are consumed with the whole
grapheme, so `alpha` also matches `ά`.

## Configuration

`shorthand` is a boolean option, defaulting to `true`. Set it to `false` to
disable both fraction shorthand and direct matching of styled letters/digits:

```lua
require("flash-any").setup({
  sources = { { name = "latex", shorthand = false } },
})
```

Shorthand uses bare inputs such as `R` and `1/2`; `backslash` and `braces`
control command forms only and do not affect shorthand.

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

`braces` is a string option, defaulting to `"optional"`:

| Value | Accepted fraction command input |
| --- | --- |
| `"optional"` (default) | `frac{1}{2}` and `frac12` |
| `"required"` | `frac{1}{2}` only |

For strict braces, combine the settings in the same source declaration:

```lua
require("flash-any").setup({
  sources = { { name = "latex", backslash = "optional", braces = "required" } },
})
```

Braces are kept or removed together, so each TSV code has at most two brace forms.
The independent backslash setting can double these forms. Argument-free commands
such as `alpha` are unaffected by `braces`. All six option combinations use the
same build-time converter; no runtime parser or core changes are needed.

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
a file converter. This minimal example adds a backslash and keeps braces, equivalent
to `backslash = "required", braces = "required", shorthand = false`; adapt it for your own rules. Save it as `latex-converter.lua` in your Neovim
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

Code and original symbol mappings: [MIT](LICENSE). Unicode-derived parameter
mappings retain the [Unicode License V3](licenses/Unicode-3.0.txt).
[Provenance and mapping conventions](THIRD_PARTY.md).
