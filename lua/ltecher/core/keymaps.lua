vim.g.mapleader = " "

vim.g.last_compile_command = ""
vim.g.last_compile_bufnr = -1

local function run_compile_command()
	local command = vim.fn.input({
		prompt = "Compile command: ",
		default = vim.g.last_compile_command,
		completion = "command",
	})

	if command == "" then
		return
	end

	vim.g.last_compile_command = command

	local bufnr = vim.g.last_compile_bufnr
	local reuse =
		vim.api.nvim_buf_is_valid(bufnr)
		and vim.bo[bufnr].buftype == "terminal"
		and vim.b[bufnr].terminal_job_id == nil

	local found_buffer = false

	if reuse then
		local win = nil
		for _, w in ipairs(vim.api.nvim_list_wins()) do
			if vim.api.nvim_win_get_buf(w) == bufnr then
				win = w
				break
			end
		end

		if win then
			vim.api.nvim_set_current_win(win)
			found_buffer = true
		end
	end

	if not found_buffer then
		vim.cmd("botright split")
	end

	vim.cmd.terminal(command)
	vim.g.last_compile_bufnr = vim.api.nvim_get_current_buf()

	if vim.api.nvim_buf_is_valid(bufnr) then
		vim.api.nvim_buf_delete(bufnr, { force = true })
	end

	vim.cmd.startinsert()
end

local keymap = vim.keymap

keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })
keymap.set("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })
keymap.set("n", "<C-s>", ":w<CR>", { desc = "Save file" })

-- Numbers
keymap.set("n", "<leader>+", "<C-a>", { desc = "Increment number" })
keymap.set("n", "<leader>-", "<C-x>", { desc = "Decrement number" })

-- Terminal
keymap.set("t", "<A-x>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
keymap.set("n", "<leader>cc", run_compile_command, { desc = "Run compile command" })

-- Line movement
keymap.set("i", "<A-Down>", "<ESC>:m .+1<CR>==gi", { desc = "Move line down", silent = true })
keymap.set("i", "<A-Up>", "<ESC>:m .-2<CR>==gi", { desc = "Move line up", silent = true })
keymap.set("n", "<A-Down>", ":m .+1<CR>==", { desc = "Move line down", silent = true })
keymap.set("n", "<A-Up>", ":m .-2<CR>==", { desc = "Move line up", silent = true })
