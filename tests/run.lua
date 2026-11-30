-- Run from any cwd with FLASH_ANY_ROOT pointing at the core checkout.
local core = assert(vim.env.FLASH_ANY_ROOT, "set FLASH_ANY_ROOT to the core checkout")
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.runtimepath:prepend(core)
vim.opt.runtimepath:append(root)
local source = require("flash-any.source")
assert(vim.tbl_contains(source.available(), "latex"), "named source discovery")
local resolved = source.resolve({ "latex" })[2]
assert(resolved.mode == "letter")
local commands, symbols, rows = {}, {}, {}
local shorthands = {}
for _, line in ipairs(vim.fn.readfile(root .. "/lua/flash-any/tables/latex.tsv")) do
	local text, code = line:match("^([^\t]+)\t([^\t]+)$")
	assert(text and code, "invalid row: " .. line)
	assert(text:find("[\128-\255]"), "ASCII symbols should use literal matching: " .. text)
	local command, arguments = code:match("^([A-Za-z]+)(.*)$")
	assert(command and arguments:gsub("{[A-Za-z0-9]+}", "") == "", "invalid command: " .. code)
	assert(require("flash-any.grapheme").len(text) == 1, "expected one grapheme: " .. text)
	assert(not rows[line], "duplicate row: " .. line)
	assert(not commands[code] or commands[code] == text, "ambiguous command: " .. code)
	commands[code], symbols[text], rows[line] = text, true, true
	local letter = code:match("^math%a+{([A-Za-z0-9])}$")
	local numerator, denominator = code:match("^frac{(%d+)}{(%d+)}$")
	if letter or numerator then
		shorthands[text] = letter or numerator .. "/" .. denominator
	end
end
assert(vim.tbl_count(symbols) >= 200, "unexpected coverage loss")
-- Independent expectations guard the visually similar variants and command aliases.
local expected = {
	alpha = "α",
	gamma = "γ",
	Gamma = "Γ",
	epsilon = "ϵ",
	varepsilon = "ε",
	phi = "ϕ",
	varphi = "φ",
	theta = "θ",
	vartheta = "ϑ",
	sigma = "σ",
	varsigma = "ς",
	times = "×",
	sum = "∑",
	int = "∫",
	partial = "∂",
	infty = "∞",
	forall = "∀",
	emptyset = "∅",
	varnothing = "∅",
	le = "≤",
	leq = "≤",
	ne = "≠",
	neq = "≠",
	to = "→",
	rightarrow = "→",
	Rightarrow = "⇒",
	iff = "⟺",
	implies = "⟹",
	impliedby = "⟸",
	bullet = "•",
	triangle = "▵",
	mapsto = "↦",
	["in"] = "∈",
	subseteq = "⊆",
	cap = "∩",
	cup = "∪",
	lfloor = "⌊",
	rceil = "⌉",
	["mathbb{R}"] = "ℝ",
	["mathbb{C}"] = "ℂ",
	["mathbb{0}"] = "𝟘",
	["mathcal{B}"] = "ℬ",
	["mathcal{L}"] = "ℒ",
	["mathcal{l}"] = "𝓁",
	["mathcal{e}"] = "ℯ",
	["mathfrak{I}"] = "ℑ",
	["mathfrak{R}"] = "ℜ",
	["mathit{h}"] = "ℎ",
	["mathbf{x}"] = "𝐱",
	["mathsf{A}"] = "𝖠",
	["mathtt{9}"] = "𝟿",
	["frac{1}{2}"] = "½",
	["frac{1}{10}"] = "⅒",
	["frac{0}{3}"] = "↉",
}
for code, text in pairs(expected) do
	assert(commands[code] == text, code .. " mapping")
end
local temporary = vim.fn.tempname()
vim.fn.mkdir(temporary, "p")
local binary = temporary .. "/latex.bin"
require("flash-any.build").binary({ sources = { "latex" }, output = binary })
local book = require("flash-any.native").load(binary)
for _, text in ipairs({ "]", "\\", "|", "{", "}" }) do
	assert(#book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, text .. "!", nil) == 1, text)
end
for _, code in ipairs({ "lbrace", "rbrace", "lvert", "rvert", "vert" }) do
	assert(commands[code] == nil, "redundant ASCII alias: " .. code)
end
for code, text in pairs(commands) do
	-- A trailing literal forces the entire command to finish at the symbol.
	assert(#book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, code .. "!", nil) == 1, code)
	assert(
		#book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, "\\" .. code .. "!", nil) == 0,
		"implicit backslash: " .. code
	)
	assert(vim.tbl_contains(resolved.data[text], code))
	assert(not vim.tbl_contains(resolved.data[text], "\\" .. code))
end
-- Test every canonical/compact form under all six option combinations.
for _, braces in ipairs({ "optional", "required" }) do
	for _, preset in ipairs({ "none", "required", "optional" }) do
		local path = temporary .. "/" .. braces .. "-" .. preset .. ".bin"
		require("flash-any.build").binary({
			sources = { { name = "latex", backslash = preset, braces = braces } },
			output = path,
		})
		local preset_book = require("flash-any.native").load(path)
		local strict_path = temporary .. "/" .. braces .. "-" .. preset .. "-no-shorthand.bin"
		require("flash-any.build").binary({
			sources = { { name = "latex", backslash = preset, braces = braces, shorthand = false } },
			output = strict_path,
		})
		local strict_book = require("flash-any.native").load(strict_path)
		for text, shorthand in pairs(shorthands) do
			assert(
				#strict_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, shorthand .. "!", nil) == 0,
				"disabled shorthand: " .. shorthand
			)
			assert(
				#preset_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, shorthand .. "!", nil) == 1,
				braces .. "/" .. preset .. ": shorthand " .. shorthand
			)
			for _, invalid in ipairs({ "\\" .. shorthand, "{" .. shorthand .. "}" }) do
				assert(#preset_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, invalid .. "!", nil) == 0, invalid)
			end
		end
		for code, text in pairs(commands) do
			local compact = code:gsub("[{}]", "")
			for _, case in ipairs({
				{ code, preset ~= "required" },
				{ "\\" .. code, preset ~= "none" },
				{ compact, preset ~= "required" and (braces == "optional" or compact == code) },
				{ "\\" .. compact, preset ~= "none" and (braces == "optional" or compact == code) },
			}) do
				local found = #preset_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, case[1] .. "!", nil)
				assert(found == (case[2] and 1 or 0), braces .. "/" .. preset .. ": " .. case[1])
				local strict_found = #strict_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, case[1] .. "!", nil)
				assert(strict_found == found, "shorthand switch changed command: " .. case[1])
			end
		end
		for _, invalid in ipairs({ "frac1{2}", "frac{1}2", "frac{1}{2", "frac1}2" }) do
			assert(#preset_book:new_state():scan(0, 0, 1, 1, 1, { "½!" }, invalid .. "!", nil) == 0, invalid)
			assert(#preset_book:new_state():scan(0, 0, 1, 1, 1, { "½!" }, "\\" .. invalid .. "!", nil) == 0, invalid)
		end
		if preset ~= "none" then
			assert(
				#preset_book:new_state():scan(0, 0, 1, 1, 1, { "Γ⇒!" }, "\\gamma\\rightarrow!", nil, nil, true) == 1
			)
			assert(
				#preset_book:new_state():scan(0, 0, 1, 1, 1, { "Γ⇒!" }, "\\gamma\\rightarrow!", nil, nil, false) == 0
			)
		end
	end
end
for _, invalid in ipairs({ "", "true", "false", 0, 1, {} }) do
	assert(not pcall(source.resolve, { { name = "latex", shorthand = invalid } }), "invalid shorthand option")
end
for text, shorthand in pairs(shorthands) do
	assert(vim.tbl_contains(resolved.data[text], shorthand), "configured instances must not change default shorthand")
end
for _, invalid in ipairs({ false, true, "", "none", 1, {} }) do
	assert(not pcall(source.resolve, { { name = "latex", braces = invalid } }), "invalid braces option")
end
for _, invalid in ipairs({ false, true, "", "both", 1, {} }) do
	assert(not pcall(source.resolve, { { name = "latex", backslash = invalid } }), "invalid backslash option")
end
assert(not vim.tbl_contains(resolved.data["α"], "\\alpha"), "configured instances must not change default data")
for _, insensitive in ipairs({ false, true }) do
	assert(
		#book:new_state():scan(0, 0, 1, 1, 1, { "Γ!" }, "gamma!", nil, nil, insensitive) == (insensitive and 1 or 0)
	)
	assert(
		#book:new_state():scan(0, 0, 1, 1, 1, { "γ!" }, "Gamma!", nil, nil, insensitive) == (insensitive and 1 or 0)
	)
end
for _, query in ipairs({ "alpha + beta to infty!", "α + beta → infty!" }) do
	assert(#book:new_state():scan(0, 0, 1, 1, 1, { "α + β → ∞!" }, query, nil) == 1, query)
end
for _, query in ipairs({ "alph!", "\\alpha!", "\\alph!", "ALPHA!", "\\\\alpha!", "unknown!", "alpha{}!" }) do
	assert(#book:new_state():scan(0, 0, 1, 1, 1, { "α!" }, query, nil) == 0, query)
end
assert(#book:new_state():scan(0, 0, 1, 1, 2, { "α", "β" }, "alphabeta", nil) == 0, "must not cross lines")
assert(
	#book:new_state():scan(0, 0, 1, 1, 1, { "ά!" }, "alpha!", nil) == 1,
	"letter matching consumes the full accented grapheme"
)
-- Exercise the actual Neovim option path; changes must affect the next scan.
local native = require("flash-any.native")
local old_ignorecase, old_smartcase = vim.o.ignorecase, vim.o.smartcase
local query = "gamma!"
local state = {
	pattern = function()
		return query
	end,
}
for _, case in ipairs({
	{ false, false, "Γ!", "gamma!", 0 },
	{ true, false, "Γ!", "gamma!", 1 },
	{ true, true, "Γ!", "gamma!", 1 },
	{ true, true, "γ!", "Gamma!", 0 },
	{ true, false, "γ!", "Gamma!", 1 },
	{ true, false, "⇒!", "rightarrow!", 1 },
	{ true, true, "⇒!", "rightarrow!", 1 },
	{ true, true, "→!", "Rightarrow!", 0 },
	{ true, true, "⇒!", "Rightarrow!", 1 },
	{ false, false, "⇒!", "rightarrow!", 0 },
	{ true, true, "Γ!", "\\gamma!", 0 },
	{ true, true, "γ!", "\\Gamma!", 0 },
	{ true, true, "ℝ!", "mathbb{r}!", 1 },
	{ true, true, "𝕣!", "mathbb{R}!", 0 },
	{ true, true, "ℝ!", "mathbbR!", 1 },
	{ false, false, "ℝ!", "R!", 1 },
	{ false, false, "ℝ!", "r!", 0 },
	{ true, false, "ℝ!", "r!", 1 },
	{ true, true, "ℝ!", "r!", 1 },
	{ true, true, "𝕣!", "R!", 0 },
	{ true, false, "𝕣!", "R!", 1 },
	{ false, false, "𝟘!", "0!", 1 },
}) do
	vim.o.ignorecase, vim.o.smartcase = case[1], case[2]
	query = case[4]
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { case[3] })
	assert(#native.get(0, state, { from = { 1, 0 }, to = { 1, 64 } }, book) == case[5], query)
end
vim.o.ignorecase, vim.o.smartcase = old_ignorecase, old_smartcase
-- Run the exact converter and setup blocks from both READMEs.
for _, name in ipairs({ "README.md", "README.zh-CN.md" }) do
	local document = table.concat(vim.fn.readfile(root .. "/" .. name), "\n")
	local conversion = assert(document:match("```lua\n(%-%- latex%-converter%.lua.-)\n```"))
	local configuration, preset_configuration
	for block in document:gmatch("```lua\n(.-)\n```") do
		if block:find('backslash = "optional"', 1, true) then
			preset_configuration = block
		end
		if block:find('converter = vim.fn.stdpath("config")', 1, true) then
			configuration = block
		end
	end
	assert(preset_configuration, "missing named preset example")
	local converter_path = temporary .. "/latex-converter.lua"
	vim.fn.writefile(vim.split(conversion, "\n", { plain = true }), converter_path)
	local captured
	local capture_vim = setmetatable(
		{ fn = setmetatable({
			stdpath = function()
				return temporary
			end,
		}, { __index = vim.fn }) },
		{ __index = vim }
	)
	local chunk = assert(loadstring(assert(configuration)))
	setfenv(chunk, {
		vim = capture_vim,
		assert = assert,
		require = function(module)
			assert(module == "flash-any")
			return {
				setup = function(opts)
					captured = opts
				end,
			}
		end,
	})
	chunk()
	local output = temporary .. "/custom.bin"
	require("flash-any.build").binary({ sources = assert(captured).sources, output = output })
	local custom = native.load(output)
	assert(#custom:new_state():scan(0, 0, 1, 1, 1, { "α + Γ!" }, "\\alpha + \\Gamma!", nil) == 1)
	assert(#custom:new_state():scan(0, 0, 1, 1, 1, { "Γ!" }, "\\gamma!", nil, nil, true) == 1)
	assert(#custom:new_state():scan(0, 0, 1, 1, 1, { "α!" }, "alpha!", nil) == 0)
	assert(#custom:new_state():scan(0, 0, 1, 1, 1, { "ℝ!" }, "\\mathbb{R}!", nil) == 1)
	assert(#custom:new_state():scan(0, 0, 1, 1, 1, { "ℝ!" }, "\\mathbbR!", nil) == 0)
	local preset_chunk = assert(loadstring(preset_configuration))
	setfenv(preset_chunk, getfenv(chunk))
	preset_chunk()
	require("flash-any.build").binary({ sources = assert(captured).sources, output = output })
	local optional = native.load(output)
	assert(#optional:new_state():scan(0, 0, 1, 1, 1, { "α!" }, "alpha!", nil) == 1)
	assert(#optional:new_state():scan(0, 0, 1, 1, 1, { "α!" }, "\\alpha!", nil) == 1)
end
for _, pattern in ipairs({ "mathbb{R} + frac{1}{2}!", "mathbbR + frac12!", "ℝ + frac12!", "R + 1/2!" }) do
	assert(#book:new_state():scan(0, 0, 1, 1, 1, { "ℝ + ½!" }, pattern, nil) == 1, pattern)
end
-- Letter matching consumes combining suffixes together with the encoded symbol.
assert(#book:new_state():scan(0, 0, 1, 1, 1, { "ℝ́!" }, "mathbbR!", nil) == 1)
assert(#book:new_state():scan(0, 0, 1, 1, 1, { "ℝ́!" }, "R!", nil) == 1)
assert(#book:new_state():scan(0, 0, 1, 1, 1, { "ℝ𝐑𝖱R!" }, "RRRR!", nil) == 1)
assert(#book:new_state():scan(0, 0, 1, 1, 1, { "⅒!" }, "1/10!", nil) == 1)
for _, invalid in ipairs({ "12", "1/20", "2/4", "01/2", "1 / 2" }) do
	assert(#book:new_state():scan(0, 0, 1, 1, 1, { "½!" }, invalid .. "!", nil) == 0, invalid)
end
-- Configured matcher overrides are owned by the core.
assert(source.resolve({ { name = "latex", matcher = "prefix" } })[2].mode == "prefix")
-- Exercise real setup, the async worker, cache reuse and matching in fresh processes.
local smoke = temporary .. "/smoke.lua"
vim.fn.writefile({
	'dofile(assert(vim.env.FLASH_ANY_SOURCE_ROOT) .. "/minimal.lua")',
	'local native = require("flash-any.native")',
	"local book, failure",
	'local ready = native.load(nil, { "latex" }, function(value, err) book, failure = value, err end)',
	"book = ready or book",
	'assert(vim.wait(10000, function() return book ~= nil or failure ~= nil end), "async setup timed out")',
	"assert(not failure, failure)",
	'assert(#book:new_state():scan(0, 0, 1, 1, 1, { "α + β → ∞!" }, "alpha + beta to infty!", nil) == 1)',
	'assert(#book:new_state():scan(0, 0, 1, 1, 1, { "ℝ + ½!" }, "R + 1/2!", nil) == 1)',
	'assert(vim.fn.maparg("s", "n") ~= "")',
}, smoke)
for _ = 1, 2 do
	local result = vim.system({ vim.v.progpath, "--clean", "-l", smoke }, {
		cwd = temporary,
		env = {
			FLASH_ANY_ROOT = core,
			FLASH_ANY_SOURCE_ROOT = root,
			FLASH_NVIM_PATH = vim.env.FLASH_NVIM_PATH or core .. "/.dev/flash.nvim",
			XDG_CACHE_HOME = temporary .. "/cache",
			XDG_STATE_HOME = temporary .. "/state",
			NVIM_LOG_FILE = temporary .. "/nvim.log",
		},
		text = true,
	}):wait()
	assert(result.code == 0, (result.stdout or "") .. (result.stderr or ""))
end
vim.fn.delete(temporary, "rf")
print(
	("latex: %d symbols / %d commands; native matching and fresh setup passed"):format(
		vim.tbl_count(symbols),
		vim.tbl_count(commands)
	)
)
