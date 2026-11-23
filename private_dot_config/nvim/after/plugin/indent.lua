-- Match Biome's default indentation for supported filetypes.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("config_biome_indent", { clear = true }),
  pattern = { "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc" },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.softtabstop = 0
    vim.opt_local.expandtab = false

    local undo = "setlocal tabstop< shiftwidth< softtabstop< expandtab<"
    vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. " | " .. undo) or undo
  end,
})
