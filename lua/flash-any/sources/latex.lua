return {
	version = 5,
	build = function(opts)
		local backslash = opts and opts.backslash
		if backslash == nil then
			backslash = "none"
		end
		assert(
			backslash == "none" or backslash == "required" or backslash == "optional",
			"latex.backslash must be none, required or optional"
		)
		local braces = opts and opts.braces
		if braces == nil then
			braces = "optional"
		end
		assert(braces == "optional" or braces == "required", "latex.braces must be optional or required")
		local source = { matcher = "letter" }
		if backslash == "none" and braces == "required" then
			source.codetable = "latex"
		else
			source.data = require("flash-any.table").load("latex", {
				convert = function(codes)
					local result = {}
					for _, code in ipairs(codes) do
						local forms = { code }
						if braces == "optional" then
							local compact = code:gsub("[{}]", "")
							if compact ~= code then
								forms[2] = compact
							end
						end
						for _, form in ipairs(forms) do
							if backslash ~= "required" then
								result[#result + 1] = form
							end
							if backslash ~= "none" then
								result[#result + 1] = "\\" .. form
							end
						end
					end
					return result
				end,
			})
		end
		return source
	end,
}
