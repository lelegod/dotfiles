vim.lsp.config('ts_ls', {
  cmd = { 'typescript-language-server', '--stdio' },
  filetypes = {
    'javascript', 'javascriptreact',
    'typescript', 'typescriptreact',
  },
  root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
})

vim.lsp.config('pyright', {
  cmd = { 'pyright-langserver', '--stdio' },
  filetypes = { 'python' },
  root_markers = {
    'pyproject.toml', 'setup.py', 'setup.cfg',
    'requirements.txt', 'pyrightconfig.json', '.git',
  },
})

vim.lsp.config('ruff', {
  cmd = { 'ruff', 'server' },
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },
  -- pyright already answers hover; without this both reply and you get two popups
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

-- clangd is Apple's (/usr/bin/clangd, ships with Xcode). --query-driver lets it
-- ask Homebrew's g++ for its headers, so bits/stdc++.h resolves; the compiler
-- itself is picked in home/.config/clangd/config.yaml
vim.lsp.config('clangd', {
  cmd = { 'clangd', '--query-driver=/opt/homebrew/bin/g++-*', '--header-insertion=never' },
  filetypes = { 'c', 'cpp', 'objc', 'objcpp' },
  root_markers = { 'compile_commands.json', 'compile_flags.txt', '.clangd', '.git' },
})

-- one name per language server; adding a language is a config block above plus a name here
vim.lsp.enable({ 'ts_ls', 'pyright', 'ruff', 'clangd' })

-- completion as you type, from whichever server attaches. servers only ask to be
-- triggered on characters like '.' or '->', so add every identifier character too;
-- otherwise the menu waits until you hit a dot
local word_chars = {}
for c in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'):gmatch('.') do
  table.insert(word_chars, c)
end
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client or not client:supports_method('textDocument/completion') then
      return
    end
    local provider = client.server_capabilities.completionProvider
    provider.triggerCharacters = vim.list_extend(provider.triggerCharacters or {}, word_chars)
    vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
  end,
})
