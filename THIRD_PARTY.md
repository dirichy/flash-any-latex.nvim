# Provenance / 来源

The original bare-command symbol associations are independently hand-maintained
and released under MIT. Fixed-argument alphabet and fraction mappings are derived
from UnicodeData and retain the Unicode License V3. No fonts or third-party TeX
source files are distributed.
原有裸命令符号映射为独立手工维护，使用 MIT；固定参数的字母样式及分数映射派生自 UnicodeData，
保留 Unicode License V3。不分发字体或第三方 TeX 源文件。

## Parameter mappings / 参数映射

- Input: [UnicodeData 17.0.0](https://www.unicode.org/Public/17.0.0/ucd/UnicodeData.txt).
- SHA256: `2e1efc1dcb59c575eedf5ccae60f95229f706ee6d031835247d843c11d96470c`.
- License: [Unicode License V3](licenses/Unicode-3.0.txt), Copyright © 1991–2026 Unicode, Inc.
- Generator: [scripts/update-parameters.py](scripts/update-parameters.py).

The generator selects seven mathematical Latin alphabet styles by Unicode names
and font decompositions, using BMP letterlike symbols to fill unassigned alphabet
positions (including italic h → ℎ). It adds the 19 named vulgar fractions by their
numeric values. Every generated target is one codepoint and therefore one grapheme;
the source's acceptance boundary remains one complete grapheme, not one codepoint.
生成器按 Unicode 名称和字体分解提取七种数学拉丁字母样式，以 BMP 字母形符号补齐空位
（包括斜体 h → ℎ）；按数值添加 19 个预组分数。生成目标均为单码点，因而也是单字素；
source 的收录边界仍是完整字素，不限制码点数量。

The committed TSV is complete; installing the plugin requires no Python or data
downloads. The generator replaces only its seven font-command families and frac,
leaving other maintained mappings intact. The current upstream selection contains
no multi-grapheme target strings.
完整 TSV 随包提交，安装不需要 Python 或下载数据。生成器只替换七类字体命令及 frac，
保留其他手工条目。当前所选上游数据没有多字素目标文本。

## Command references / 命令参考

- [LaTeX standard math declarations](https://github.com/latex3/latex2e/blob/main/base/fontdef.dtx).
- [AMS math](https://ctan.org/pkg/amsmath) and [AMS fonts](https://ctan.org/pkg/amsfonts).
- [Unicode-math symbol conventions](https://github.com/latex3/unicode-math/blob/master/unicode-math-table.tex).

These projects retain their own licenses and are references rather than shipped
inputs. Traditional epsilon/phi variants are preserved. Unicode equivalents do not
imply TeX macro expansion, package availability or font selection.
这些项目保留各自许可，仅作参考，不作为随包输入。保留传统 epsilon/phi 变体；Unicode 对应关系
不意味着执行 TeX 宏、检查包是否可用或选择排版字体。

The TSV stores complete canonical commands without a leading backslash. The
build-time converter can omit all argument braces together and/or add a leading
backslash, according to the documented presets. It also adds font arguments and
slash-separated fractions as shorthand unless `shorthand = false`. Other aliases are explicit rows.
TSV 保存不带前导反斜杠、参数花括号完整的命令。构建时 converter 按预设统一省略全部参数
花括号和／或添加前导反斜杠，默认增加字体参数和斜杠分数简码（`shorthand = false` 可关闭），其余别名在码表中显式列出。

The demo workflow is adapted from flash-any.nvim's MIT-licensed source template;
the package retains the same copyright notice in LICENSE.
演示工作流复用核心的 MIT 模板，LICENSE 保留其版权声明。
