local root_markers = { '.git' }

return {
  cmd = { 'efm-langserver' },
  filetypes = {
    'astro',
    'css',
    'graphql',
    'html',
    'javascript',
    'javascriptreact',
    'json',
    'jsonc',
    'lua',
    'markdown',
    'python',
    'scss',
    'sh',
    'sql',
    'toml',
    'typescript',
    'typescriptreact',
    'yaml',
    'zsh',
  },
  root_dir = function(_bufnr, on_dir)
    on_dir(vim.fs.root(0, root_markers) or vim.fn.expand('~'))
  end,
}
