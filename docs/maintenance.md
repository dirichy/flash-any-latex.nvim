# Maintenance / 维护

The factory is `lua/flash-any/sources/latex.lua`; the complete command-name table is
`lua/flash-any/tables/latex.tsv`. Each row is one complete grapheme, a real Tab and one ASCII
command without a leading backslash; fixed arguments retain their braces. Multiple aliases repeat the symbol. The factory
loads the table through one build-time conversion with the core loader for all
presets. Shorthand adds bare font arguments and slash-separated fractions by
default; `shorthand = false` disables these aliases. Optional braces produce the canonical and fully
brace-free form only, never partial combinations. Nothing
loads symbol data on a compiled-cache hit. No custom runtime matcher is needed.
工厂和完整码表分别在上述文件；每行是完整字素、真实 Tab、不含前导反斜杠的 ASCII 命令，固定参数保留花括号。
别名重复写行。工厂复用核心 loader，所有预设共用一处构建时转换；默认增加字体参数和斜杠分数简码，`shorthand = false` 可关闭。括号只有完整保留与全部省略两种形式，缓存命中不读取码表。

Bump the factory's version whenever mappings or build rules change. Update both
README counts/examples and THIRD_PARTY.md as needed. Restart Neovim after factory
changes; `require("flash-any").rebuild()` reloads edited TSV data. Do not create an
independent cache or duplicate mapping lists. Tests deliberately enforce unique
command meanings and traditional epsilon/phi variants.
修改映射或构建规则时递增工厂 version，同步两份 README 和来源说明。
修改工厂后重启；只改 TSV 可调用 rebuild。不要另建缓存或复制映射表。

## Generated parameters / 参数映射生成

Download the exact UnicodeData version and verify the hash in THIRD_PARTY.md, then:
先下载 THIRD_PARTY.md 指定版本的 UnicodeData 并核对哈希，再执行：

```sh
python3 scripts/update-parameters.py /path/to/UnicodeData.txt
```

Only generated parameter families are replaced; ordinary symbol rows remain.
Keep every text key to one complete Unicode grapheme, including combining sequences.
If a future upstream table has multi-grapheme outputs, leave them out and report
representative commands/outputs for review before adding them. Recount both
READMEs, bump the source version and verify all presets after updates.
只替换生成的参数命令族，普通符号条目保留。每个文本键限一个完整 Unicode 字素，允许组合序列。
后续上游表如出现多字素结果，先排除并列出典型命令与结果供审核，再决定是否加入。
更新后同步两份 README 数量、递增 source 版本并验证所有预设。

## Local verification / 本地验证

Set these paths to existing checkouts, from the source checkout root:
从 source 根目录执行，路径改为已有 checkout：

```sh
export FLASH_ANY_ROOT=/path/to/flash-any.nvim
export FLASH_NVIM_PATH=/path/to/flash.nvim
export FLASH_ANY_SOURCE_ROOT="$PWD"
NVIM_LOG_FILE=/tmp/flash-any-latex.log nvim --clean -l tests/run.lua
NVIM_LOG_FILE=/tmp/flash-any-latex.log nvim --clean -u minimal.lua sample.txt
```

Press s, type alpha, select a label on α; repeat with Gamma and the mixed query
alpha + beta to infty. The tests exercise every bare command using the C matcher, reject implicit
backslash aliases by default, exercise all six brace/backslash combinations with shorthand enabled and disabled, and verify the README converter example, incorrect/partial inputs, case behavior, grapheme boundaries, mixed
literal input and real setup/background builds/cache reuse in fresh processes.
按 s 输入 alpha 并确认 α 落点，再测 Gamma 和混输。自动测试覆盖全部无反斜杠命令、默认拒绝隐式反斜杠别名、六种括号／反斜杠组合与简码开关、README 转换器示例、
错误与不完整输入、大小写、字素边界、混输、全新进程中的真实 setup 与后台构建和缓存。

Formatting and diagnostics / 格式与诊断：

```sh
stylua --check lua tests minimal.lua demo.lua
lua-language-server --check=. --configpath=/path/to/luarc.json --checklevel=Hint
```

For LuaLS, add the actual Neovim runtime Lua and FLASH_ANY_ROOT/lua to workspace.library
in your local configuration; do not disable diagnostics. Use --configpath to point at that local configuration.
LuaLS 的 workspace.library 应包含真实 Neovim runtime/lua 和核心 lua；不要禁用诊断。
用 --configpath 指向本地配置。

## Demo / 演示

`demo.lua` uses named `latex`, not a recording-only dictionary. From the core root:
演示复用具名 latex。在核心仓库根目录执行：

```sh
FLASH_ANY_SOURCE_PATH=/path/to/source-parent nvim --clean -l demos/prepare-table.lua /path/to/flash-any-latex.nvim/demo.lua
FLASH_ANY_SOURCE_PATH=/path/to/source-parent sh demos/record.sh table /path/to/flash-any-latex.nvim/demo.lua
```

The source directory must be named flash-any-latex.nvim. Install the recorder tools
and fonts documented in the core recording guide first. Outputs live in the core's
demos/output. Check table-verification.json (verified, every cursor and unchanged
fixture), table-media.json and actual frames. The demo uses the default bare
command names. The workflow follows core main;
rerun a new source workflow after core updates. CI tests gate demo recording/publication.
目录名应为 flash-any-latex.nvim，先按核心说明安装录制依赖和字体。输出在核心 demos/output，
检查实际光标、样例未修改、验证报告、媒体信息和关键帧。演示使用默认的无反斜杠命令名。
CI 测试通过后才录制和发布演示。

Before the first remote demo release, README workflow links are intentional. After
publication replace that paragraph in both READMEs with:
首次发布前 README 使用工作流链接；发布后同步替换两份 README 的演示段落：

```markdown
![LaTeX math symbols](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.gif)

[MP4](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table.mp4) · [Verification report](https://github.com/dirichy/flash-any-latex.nvim/releases/download/demos/table-verification.json)
```

Remove the unpublished-installation notice only after creating the remote repository.
Verify all three release URLs and run the README's public installation configuration
from a fresh checkout. Local tests and recordings do not establish remote publication.
远端仓库存在后移除未发布提示；核对三个附件地址，并用全新 checkout 验证公开安装配置。
本地验证通过不等于已完成远端发布。
