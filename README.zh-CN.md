# flash-any-latex.nvim

[English](README.md)

用熟悉的 LaTeX 命令名，在 [flash-any.nvim](https://github.com/dirichy/flash-any.nvim)
中搜索 Unicode 数学符号。输入 `alpha` 匹配 α，同一次查询可混用命令和原文。

![LaTeX math symbols](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.gif)

[MP4](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.mp4) · [Verification report](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table-verification.json)

## 安装

需要 Neovim 0.11+、flash.nvim、flash-any.nvim，以及核心所需的 C 编译器。
本 source 不需要安装 TeX，也没有下载或编译步骤。
使用 lazy.nvim 安装：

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

`build` 用于安装和更新时提前编译，可省略；setup 仍会按需自动编译。

source 必须在核心 setup 前加载。其他管理器将这三个插件加入 runtimepath 后调用：

```lua
require("flash-any").setup({ sources = { "latex" } })
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash-any").jump() end)
```

## 用法

按 `s`，输入查询，再选择标签；搜索时保持英文输入。

| 缓冲区文字 | 查询 |
| --- | --- |
| α | `alpha` |
| γ / Γ | `gamma` / `Gamma` |
| ≤ / ≠ / ∅ | `leq` / `neq` / `emptyset` |
| ∑ / ∫ / ∞ | `sum` / `int` / `infty` |
| ℝ / ℒ / 𝐱 | `R` / `L` / `x`，或 `mathbb{R}` / `mathcal{L}` / `mathbf{x}` |
| ½ | `1/2`、`frac{1}{2}` 或 `frac12` |
| α + β → ∞ | `alpha + beta to infty` |

收录 657 个字素符号、677 条原始命令编码，覆盖希腊字母及变体、四则运算、关系、集合、逻辑、箭头、
大型运算符、微积分、定界符和常见字母形符号，见[完整码表](lua/flash-any/tables/latex.tsv)。
包含 `le`/`leq`、`ne`/`neq`、`to`/`rightarrow`、`emptyset`/`varnothing` 等别名。

默认 `letter`：接着匹配后面的符号或原文前，需输入完整命令；最后一个命令尚未输完时，
仍可用前缀预览候选。所有命令名都遵循 Neovim 的 `ignorecase`、`smartcase`，箭头也一样：

| 选项 | 查询 | 匹配 |
| --- | --- | --- |
| `noignorecase` | `gamma` / `Gamma` | 分别匹配 γ / Γ |
| `ignorecase` | `gamma` | γ 和 Γ |
| `ignorecase` | `rightarrow` | → 和 ⇒ |
| `ignorecase smartcase` | `Rightarrow` | 仅 ⇒ |

推荐同时开启两个选项：小写输入宽松匹配，含大写的命令精确匹配。

```lua
vim.opt.ignorecase = true
vim.opt.smartcase = true
```

选项修改在下次搜索生效，无需重建。大写判断作用于整条查询：`gamma Rightarrow` 全程区分大小写。
这些选项控制 ASCII 命令名比较，不自动折叠直接输入的希腊原文。

采用传统 LaTeX 变体：`epsilon` → ϵ、`varepsilon` → ε、`phi` → ϕ、`varphi` → φ。
实际字形由字体决定；`emptyset` 和 `varnothing` 都匹配 ∅，Unicode 不区分这两种字体造型。

带固定参数的命令对应一个完整字素，目前收录：

| 命令 | 参数范围 |
| --- | --- |
| `mathbb`、`mathbf`、`mathsf`、`mathtt` | `A–Z`、`a–z`、`0–9` |
| `mathcal`、`mathfrak`、`mathit` | `A–Z`、`a–z` |
| `frac` | Unicode 的 19 个预组分数，例如 `frac{1}{2}` → ½ |

默认开启简码：`1/2` 匹配 ½，`1/10` 匹配 ⅒。
字母和数字可以直接匹配对应的字体字符，例如 `R` 匹配 ℝ、𝐑、𝖱 等已收录的字体，
`0` 匹配 𝟘、𝟎、𝟢、𝟶。需要指定字体时，仍可使用完整字体命令。
简码同样遵循 `ignorecase`／`smartcase` 设置。分数只支持码表中已有的预组字符，
不做约分，例如 `2/4` 不匹配 ½，也不接受 `/` 两侧带空格。

默认可以保留或统一省略全部花括号：`mathbb{R}` / `mathbbR`、`frac{1}{2}` / `frac12`。
不接受 `frac1{2}` 等混合形式。大小写选项也作用于参数；开启 `ignorecase smartcase` 后，
`mathbb{R}` 精确匹配 ℝ，小写 `mathbb{r}` 则可匹配大小写两种形式。

本 source 使用明确的文本映射，不执行 TeX 排版或通用公式展开。
`]`、`\`、`|`、`{`、`}` 等 ASCII 符号直接按原字符匹配，不收录 `vert`、`lbrace` 等冗余命令。
`sqrt{x}`、`frac{a}{b}`
等多字素表达式不作为词条，按各自字符组合匹配；√ 使用 `surd`。字体命令对应 Unicode
数学字母，包含 ℝ、ℎ 等位于基本多文种平面的补位字符。字形由字体决定，不检查 TeX 包支持情况。

文本键以完整字素为界，不限制为一个码点。匹配不跨行、不做 Unicode 归一化，组合后缀随
整个字素一起消耗，例如 `alpha` 也匹配 `ά`。

## 配置

`shorthand` 为布尔选项，默认 `true`。设为 `false` 可同时关闭分数简码和字体字母／数字的直接匹配：

```lua
require("flash-any").setup({
  sources = { { name = "latex", shorthand = false } },
})
```

简码直接输入 `R`、`1/2` 等；`backslash` 和 `braces` 仅控制命令形式，不影响简码。

`backslash` 为字符串选项，默认 `"none"`：

| 值 | 可用于匹配符号的输入 |
| --- | --- |
| `"none"`（默认） | `alpha` |
| `"required"` | `\alpha` |
| `"optional"` | `alpha` 和 `\alpha` |

例如，通过具名 source 同时接受两种输入：

```lua
require("flash-any").setup({
  sources = { { name = "latex", backslash = "optional" } },
})
```

只想输入带反斜杠的命令时用 `backslash = "required"`，只用裸命令名时用 `"none"`。
三种预设共用同一 TSV，只在构建时转换，均遵循相同的 `ignorecase`／`smartcase` 规则。
可与核心 matcher 覆盖组合，没有 source 专有的组合限制。

`braces` 为字符串选项，默认 `"optional"`：

| 值 | 可用于匹配分数的命令输入 |
| --- | --- |
| `"optional"`（默认） | `frac{1}{2}` 和 `frac12` |
| `"required"` | 仅 `frac{1}{2}` |

需要严格保留花括号时，在同一个 source 声明里组合设置：

```lua
require("flash-any").setup({
  sources = { { name = "latex", backslash = "optional", braces = "required" } },
})
```

花括号统一保留或省略，每条 TSV 编码最多生成两种括号形式；独立的反斜杠选项最多再翻倍。
`alpha` 等无参数命令不受 `braces` 影响。六种选项组合复用同一处构建时 converter，
不增加运行时解析器，也不修改核心。

可使用核心选项，例如 `{ name = "latex", matcher = "prefix" }`
允许缩写，但会增加歧义。默认是 `letter`；`full_code` 严格区分命令大小写，`initial` 接受首字母或完整命令，
`prefix` 接受任意非空前缀。后两种模式也严格区分命令大小写。
详见[核心 source 参考](https://github.com/dirichy/flash-any.nvim/blob/main/docs/sources.md)。
可用 `sources = { "latin", "latex" }` 与其他 source 混用。

`search()` 和可选的 `char = true` 共用码表；字符模式只读一个输入键，例如 `fa`
包含命令以 a 开头的符号。输入完整命令请用 `jump()` 或 `search()`。

### 自定义 converter

常见的反斜杠偏好直接用上述预设。需要其他转换规则时，可使用文件 converter。
下面是添加反斜杠、保留花括号的最小例子，效果等同于
`backslash = "required", braces = "required", shorthand = false`；可按需修改。在 Neovim 配置目录
（`vim.fn.stdpath("config")`）保存为 `latex-converter.lua`：

```lua
-- latex-converter.lua
return function(codes)
  for i, code in ipairs(codes) do
    codes[i] = "\\" .. code
  end
  return codes
end
```

先加载本插件，再将原 setup 配置改为下面的文件 source，替代 `"latex"`；只调用一次 setup：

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

此配置接受 `\alpha`、`\Gamma`，仍遵循 `ignorecase`／`smartcase`。
转换器会将原本不带反斜杠的命令替换为带反斜杠的形式。

## 更多

- [flash-any 配置说明](https://github.com/dirichy/flash-any.nvim/blob/main/README.zh-CN.md)
- [更新码表与录制演示](docs/maintenance.md)

## 许可

代码及原有符号映射使用 [MIT](LICENSE)，Unicode 派生的参数映射保留
[Unicode License V3](licenses/Unicode-3.0.txt)。[来源及映射约定](THIRD_PARTY.md)。
