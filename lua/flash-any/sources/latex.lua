return {
	version = 1,
	build = function()
		return {
			data = require("flash-any.table").load("latex", {
				convert = function(codes)
					-- Keep command names in the TSV; derive both input forms here.
					local result = {}
					for _, code in ipairs(codes) do
						result[#result + 1] = code
						result[#result + 1] = "\\" .. code
					end
					return result
				end,
			}),
			matcher = "full_code",
		}
	end,
}
