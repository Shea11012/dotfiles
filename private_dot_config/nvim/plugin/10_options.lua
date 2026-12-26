vim.o.relativenumber = true
vim.o.cursorline = false
vim.o.clipboard = "unnamed,unnamedplus"
vim.o.wrap = true
if vim.env.SSH_TTY then vim.o.clipboard = "" end

-- 自动读取外部修改；有未保存修改时由 Neovim 提示冲突，不强制覆盖。
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermClose", "TermLeave" }, {
  group = vim.api.nvim_create_augroup("ConfigChecktime", { clear = true }),
  callback = function()
    if vim.fn.mode() == "n" and vim.fn.getcmdwintype() == "" then vim.cmd "checktime" end
  end,
})
