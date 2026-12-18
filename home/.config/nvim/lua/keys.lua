-- save by pressing Escape (only in writable file buffers)
vim.keymap.set('n', '<Esc>', function()
  if vim.bo.buftype == '' and vim.bo.modifiable then
    vim.cmd('w')
  end
end, { desc = 'Save' })
-- select all
vim.keymap.set('n', '<C-a>', 'ggVG', { desc = 'Select All' })
-- show the diagnostic under the cursor and jump straight into the popup so long ones can scroll
vim.keymap.set('n', '<C-w>d', function()
  local _, win = vim.diagnostic.open_float()
  if win then
    vim.api.nvim_set_current_win(win)
  end
end, { desc = 'Open diagnostic popup and focus it' })
-- tab / shift-tab walk the completion menu; ctrl-y accepts, ctrl-e closes it
vim.keymap.set('i', '<Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>'
end, { expr = true, desc = 'Next completion' })
vim.keymap.set('i', '<S-Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
end, { expr = true, desc = 'Previous completion' })
-- pasting over a selection no longer clobbers your clipboard
vim.cmd([[ xnoremap <expr> p 'pgv"'.v:register.'y' ]])
-- deleting and changing never touch the clipboard; only yanks do
for _, key in ipairs({ 'd', 'D', 'x', 'X', 'c', 'C', 's', 'S' }) do
  vim.keymap.set({ 'n', 'x' }, key, '"_' .. key, { desc = 'Delete without copying' })
end
-- leader+d still cuts when you actually want to move text
vim.keymap.set({ 'n', 'x' }, '<leader>d', 'd', { desc = 'Cut to clipboard' })
vim.keymap.set('n', '<leader>dd', 'dd', { desc = 'Cut line to clipboard' })

