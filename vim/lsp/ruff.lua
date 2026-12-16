local root_markers = { '.ruff.toml', 'ruff.toml', 'pyproject.toml' }

return {
  cmd = { 'ruff', 'server' },
  filetypes = { 'python' },
  root_dir = function(_bufnr, on_dir)
    local path = vim.fs.root(0, root_markers)

    if path ~= nil then
      on_dir(path)
    end
  end,
}
