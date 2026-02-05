local M = {}

M.setup = function() end

--- @class present.Slides
--- @field slides string[] The lines of the slides

--- Takes somes lines and parses them into slides.
--- @param lines string[] The lines to parse
--- @return present.Slides
local parse_slides = function(lines)
	local slides = { slides = {} }
	local current_slide = {}
	local separator = "^#"
	for _, line in ipairs(lines) do
		-- print(line, "find:", line:find(separator), "|")
		if line:find(separator) then
			if #current_slide > 0 then
				table.insert(slides.slides, current_slide)
			end
			current_slide = {}
		end
		table.insert(current_slide, line)
	end
	table.insert(slides.slides, current_slide)
	return slides
end

M.start_presentation = function()
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local parsed = parse_slides(lines)
end
-- vim.print(
parse_slides({
	"# Hello",
	"How am I doing",
	"#Fine",
	"cool thank you",
})
-- )
return M
