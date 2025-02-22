local buf = nil;
local win = nil;

vim.keymap.set("t", "<esc><esc>", "<c-\\><c-n>");
vim.keymap.set("n", "<leader>tt", vim.cmd.Term);

local function createBuffer()
  buf = vim.api.nvim_create_buf(false, true);
end

local function createWindow(opts)
  opts = opts or {};
  local width = opts.width or math.floor(vim.o.columns * 0.8);
  local height = opts.height or math.floor(vim.o.lines * 0.8);
  local col = math.floor((vim.o.columns - width) / 2);
  local row = math.floor((vim.o.lines - height) / 2);

  if (buf == nil) then
    createBuffer();
  elseif (not vim.api.nvim_buf_is_valid(buf)) then
    createBuffer();
  end

  local winConfig = {
    relative = "editor",
    width = width,
    height = height,
    col = col,
    row = row,
    style = "minimal",
    border = "rounded"
  };

  win = vim.api.nvim_open_win(buf, true, winConfig);
  if (vim.bo[buf].buftype ~= "terminal") then
    vim.cmd.term();
  end
end

vim.api.nvim_create_user_command("Term", function()
  if (win == nil) then
    createWindow();
  elseif (not vim.api.nvim_win_is_valid(win)) then
    createWindow();
  else
    vim.api.nvim_win_hide(win);
  end
end, {});
