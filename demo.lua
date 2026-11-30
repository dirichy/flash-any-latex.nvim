local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
vim.opt.runtimepath:append(root)
return {
	title = "LaTeX commands → math symbols",
	text_name = "LaTeX math symbols",
	sources = { "latex" },
	examples = {
		{
			title = "Command names: alpha → α",
			text = "α",
			pattern = "alpha",
			checkpoints = { "al", "alpha" },
		},
		{
			title = "Case matters: Gamma → Γ",
			text = "Γ",
			pattern = "Gamma",
			checkpoints = { "G", "Gamma" },
		},
		{
			title = "Optional braces: mathbbR → ℝ",
			text = "ℝ",
			pattern = "mathbbR",
			checkpoints = { "mathbb", "mathbbR" },
		},
		{
			title = "One grapheme: frac12 → ½",
			text = "½",
			pattern = "frac12",
			checkpoints = { "frac", "frac12" },
		},
		{
			title = "Mix commands with literal text",
			text = "α + β → ∞",
			pattern = "alpha + beta to infty",
			checkpoints = { "alpha", "alpha + beta", "alpha + beta to infty" },
		},
	},
}
