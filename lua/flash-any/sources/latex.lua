return {
	version = 4,
	build = function(opts)
		local backslash = opts and opts.backslash
		if backslash == nil then
			backslash = "none"
		end
		assert(
			backslash == "none" or backslash == "required" or backslash == "optional",
			"latex.backslash must be none, required or optional"
		)
		local source = { matcher = "letter" }
		if backslash == "none" then
			source.codetable = "latex"
		else
			source.data = require("flash-any.table").load("latex", {
				convert = function(codes)
					local result = {}
					for _, code in ipairs(codes) do
						if backslash == "optional" then
							result[#result + 1] = code
						end
						result[#result + 1] = "\\" .. code
					end
					return result
				end,
			})
		end
		return source
	end,
}
