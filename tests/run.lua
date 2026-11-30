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
for _, line in ipairs(vim.fn.readfile(root .. "/lua/flash-any/tables/latex.tsv")) do
	local text, code = line:match("^([^\t]+)\t([A-Za-z]+)$")
	assert(text and code, "invalid row: " .. line)
	assert(require("flash-any.grapheme").len(text) == 1, "expected one grapheme: " .. text)
	assert(not rows[line], "duplicate row: " .. line)
	assert(not commands[code] or commands[code] == text, "ambiguous command: " .. code)
	commands[code], symbols[text], rows[line] = text, true, true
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
}
for code, text in pairs(expected) do
	assert(commands[code] == text, code .. " mapping")
end
local temporary = vim.fn.tempname()
vim.fn.mkdir(temporary, "p")
local binary = temporary .. "/latex.bin"
require("flash-any.build").binary({ sources = { "latex" }, output = binary })
local book = require("flash-any.native").load(binary)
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
-- Presets must accept exactly the documented forms for every table entry.
for _, preset in ipairs({ "none", "required", "optional" }) do
	local path = temporary .. "/" .. preset .. ".bin"
	require("flash-any.build").binary({ sources = { { name = "latex", backslash = preset } }, output = path })
	local preset_book = require("flash-any.native").load(path)
	for code, text in pairs(commands) do
		local bare = #preset_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, code .. "!", nil)
		local slash = #preset_book:new_state():scan(0, 0, 1, 1, 1, { text .. "!" }, "\\" .. code .. "!", nil)
		assert(bare == (preset == "required" and 0 or 1), preset .. ": " .. code)
		assert(slash == (preset == "none" and 0 or 1), preset .. ": \\" .. code)
	end
	if preset ~= "none" then
		assert(#preset_book:new_state():scan(0, 0, 1, 1, 1, { "Γ⇒!" }, "\\gamma\\rightarrow!", nil, nil, true) == 1)
		assert(#preset_book:new_state():scan(0, 0, 1, 1, 1, { "Γ⇒!" }, "\\gamma\\rightarrow!", nil, nil, false) == 0)
		assert(
			#preset_book
					:new_state()
					:scan(0, 0, 1, 1, 1, { "α + β → ∞!" }, "\\alpha + \\beta \\to \\infty!", nil) == 1
		)
	end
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
	local preset_chunk = assert(loadstring(preset_configuration))
	setfenv(preset_chunk, getfenv(chunk))
	preset_chunk()
	require("flash-any.build").binary({ sources = assert(captured).sources, output = output })
	local optional = native.load(output)
	assert(#optional:new_state():scan(0, 0, 1, 1, 1, { "α!" }, "alpha!", nil) == 1)
	assert(#optional:new_state():scan(0, 0, 1, 1, 1, { "α!" }, "\\alpha!", nil) == 1)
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
