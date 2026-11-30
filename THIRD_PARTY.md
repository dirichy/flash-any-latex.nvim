# Provenance / 来源

The TSV is a small, independently hand-maintained list of factual associations
between established LaTeX/AMS command names and Unicode symbols, released under
this package's MIT license. It is not an extracted or modified upstream dictionary.
No third-party source files, fonts or generated symbol tables are distributed.
码表是独立手工维护的 LaTeX/AMS 命令与 Unicode 符号对应事实，按本包 MIT 许可发布，
没有抽取或修改第三方词典，也不分发上游源码、字体或生成表。

References / 核对参考：

- LaTeX Project, standard math symbol declarations:
  https://github.com/latex3/latex2e/blob/main/base/fontdef.dtx
- American Mathematical Society, AMS math documentation:
  https://ctan.org/pkg/amsmath and https://ctan.org/pkg/amsfonts
- Unicode mathematical symbol naming and alternative Unicode-math conventions:
  https://github.com/latex3/unicode-math/blob/master/unicode-math-table.tex

These projects retain their own licenses; they are reference material, not shipped
inputs. Since there is no imported data file, there is no upstream input hash or
regeneration/download step. The authoritative release input is this package's TSV.
参考项目各自保留原许可，不作为随包输入；没有导入文件及输入哈希，不需要下载或再生成。
本包 TSV 是发布时的唯一命令名数据来源。

Conventions / 约定：

- Traditional LaTeX epsilon/phi variants, rather than assuming Unicode character
  names are identical to TeX commands / 不按 Unicode 字符名称猜测 TeX 变体。
- Unicode glyph equivalents, without interpreting TeX layout, font style, macro
  expansion, package availability or mathematical meaning / 只匹配字符，不解释排版与宏。
- Command names omit the backslash in the TSV. The `required` and `optional`
  backslash presets derive prefixed forms only during building / TSV 只存裸命令名，
  required 和 optional 预设仅在构建时派生反斜杠形式。

The demo workflow is adapted from flash-any.nvim's MIT-licensed source template;
the package retains the same copyright notice in LICENSE.
演示工作流复用核心的 MIT 模板，LICENSE 保留其版权声明。
