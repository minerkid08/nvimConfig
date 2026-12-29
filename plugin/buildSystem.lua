local function run_async_to_buffer(cmd)
	-- 1. Create a new scratch buffer
	--vim.cmd("vsplit") -- or "split" for horizontal
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_win_set_buf(0, buf)
	local channel = vim.api.nvim_open_term(buf, {});

	-- Set some nice buffer options


	-- 2. Define callback to append output line-by-line
	local function append_output(_, data, _)
		if data then
			vim.schedule(function()
				-- Filter out empty trailing strings from jobstart
				for _, line in ipairs(data) do
					if line ~= "" or #data > 1 then
						vim.api.nvim_chan_send(channel, line .. "\r\n");
					end
				end
			end);
		end
	end

	-- 3. Start the job asynchronously
	vim.fn.jobstart(cmd, {
		stdout_buffered = false,
		stderr_buffered = false,
		on_stdout = append_output,
		on_stderr = append_output,
		on_exit = function(_, exit_code, _)
			vim.schedule(function()
				vim.bo[buf].modifiable = true
				vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "", string.format("[Process exited with code %d]", exit_code) })
				vim.bo[buf].modifiable = false
			end)
		end,
	})
end

local function buildCmd(opts)
	--local e = vim.system("build " .. opts.args[1]);
	run_async_to_buffer("build buildScript clean");
end

vim.api.nvim_create_user_command("Build", buildCmd, {});
