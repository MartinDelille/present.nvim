local function create_floating_window(opts)
	opts = opts or {}
	local width = opts.width or vim.o.columns
	local height = opts.height or vim.o.lines
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local buf = vim.api.nvim_create_buf(false, true)

	local win_config = {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = { " ", " ", " ", " ", " ", " ", " ", " " },
	}

	local win = vim.api.nvim_open_win(buf, true, win_config)

	return { buf = buf, win = win }
end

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

M.start_presentation = function(opts)
	opts = opts or {}
	opts.bufnr = opts.bufnr or 0
	local lines = vim.api.nvim_buf_get_lines(opts.bufnr, 0, -1, false)
	local parsed = parse_slides(lines)
	local float = create_floating_window()

	vim.api.nvim_buf_set_lines(float.buf, 0, -1, false, parsed.slides[1])

	local current_slide = 1
	vim.keymap.set("n", "n", function()
		current_slide = math.min(current_slide + 1, #parsed.slides)
		vim.api.nvim_buf_set_lines(float.buf, 0, -1, false, parsed.slides[current_slide])
	end, { buffer = float.buf })

	vim.keymap.set("n", "p", function()
		current_slide = math.max(current_slide - 1, 1)
		vim.api.nvim_buf_set_lines(float.buf, 0, -1, false, parsed.slides[current_slide])
	end, { buffer = float.buf })

	vim.keymap.set("n", "q", function()
		vim.api.nvim_win_close(float.win, true)
	end, { buffer = float.buf })

	local restore = {
		cmdheight = {
			original = vim.o.cmdheight,
			present = 0,
		},
	}

	for option, config in pairs(restore) do
		vim.opt[option] = config.present
	end

	vim.api.nvim_create_autocmd("BufLeave", {
		buffer = float.buf,
		callback = function()
			for option, config in pairs(restore) do
				vim.opt[option] = config.original
			end
		end,
	})
end

return M
