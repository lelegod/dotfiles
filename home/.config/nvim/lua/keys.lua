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
-- true when the cursor sits in leading whitespace, short of where the filetype would indent this line
local function below_indent()
  local lnum, col = unpack(vim.api.nvim_win_get_cursor(0))
  if vim.api.nvim_get_current_line():sub(1, col):find('%S') then
    return false
  end
  local keys = vim.bo.indentexpr ~= '' and vim.bo.indentkeys or vim.bo.cinkeys
  if not keys:find('!^F', 1, true) then
    return false  -- ctrl-f does nothing in this filetype, so leave tab alone
  end
  local target = -1
  if vim.bo.indentexpr ~= '' then
    vim.v.lnum = lnum
    local view = vim.fn.winsaveview()  -- indentexprs are allowed to move the cursor
    local ok, result = pcall(vim.fn.eval, vim.bo.indentexpr)
    vim.fn.winrestview(view)
    target = ok and tonumber(result) or -1
  elseif vim.bo.cindent then
    target = vim.fn.cindent(lnum)
  end
  return vim.fn.indent(lnum) < target
end
-- tab / shift-tab walk the completion menu; ctrl-y accepts, ctrl-e closes it
-- with no menu, tab jumps straight to the correct indent (ctrl-f reindents), then acts as a normal tab
vim.keymap.set('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return '<C-n>'
  end
  return below_indent() and '<C-f>' or '<Tab>'
end, { expr = true, desc = 'Next completion or indent' })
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

