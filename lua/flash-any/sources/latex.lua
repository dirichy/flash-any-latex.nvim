return {
	version = 6,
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
		local shorthand = opts and opts.shorthand
		if shorthand == nil then
			shorthand = true
		end
		assert(type(shorthand) == "boolean", "latex.shorthand must be a boolean")
		local source = { matcher = "letter" }
		source.data = require("flash-any.table").load("latex", {
			convert = function(codes)
				local result = {}
				for _, code in ipairs(codes) do
					-- Shorthand is independent of command punctuation preferences.
					local letter = code:match("^math%a+{([A-Za-z0-9])}$")
					local numerator, denominator = code:match("^frac{(%d+)}{(%d+)}$")
					if shorthand and letter then
						result[#result + 1] = letter
					elseif shorthand and numerator then
						result[#result + 1] = numerator .. "/" .. denominator
					end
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
		return source
	end,
}
