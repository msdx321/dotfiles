local config = vim.fn.stdpath("config")
local lockfile = config .. "/lazy-lock.json"
local root = vim.fn.stdpath("data") .. "/lazy/"
assert(vim.fn.has("nvim-0.11.2") == 1, "Neovim 0.11.2 or newer is required")
assert(
  vim.fn.filereadable(config .. "/init.lua") == 1 and vim.fn.filereadable(lockfile) == 1,
  "Missing Neovim config or lockfile. Run terminal-setup apply first."
)
local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
assert(lock["lazy.nvim"] and lock.LazyVim, "Incomplete Neovim lockfile")

-- Lazy fetches even when already up to date and can exit zero after a failed fetch.
local function mismatch()
  for name, spec in pairs(lock) do
    local head = vim.system({ "git", "-C", root .. name, "rev-parse", "HEAD" }):wait()
    if head.code ~= 0 or vim.trim(head.stdout) ~= spec.commit then
      return name
    end
  end
end

-- Publish only complete checkouts so a failed first install can be retried.
local function bootstrap(repo, entry)
  local name = vim.fn.fnamemodify(repo, ":t")
  local dir = root .. name
  if vim.uv.fs_stat(dir) then
    assert(vim.uv.fs_stat(dir .. entry), "Incomplete checkout: " .. dir)
    return
  end
  local rev = assert(lock[name].commit)
  local stage = assert(vim.uv.fs_mkdtemp(root .. ".install-XXXXXX"))
  local url = "https://github.com/" .. repo .. ".git"
  local result = vim.system({ "git", "clone", "--filter=blob:none", "--no-checkout", url, stage }):wait()
  if result.code == 0 then
    result = vim.system({ "git", "-C", stage, "checkout", "--detach", rev }):wait()
  end
  if result.code ~= 0 then
    vim.fn.delete(stage, "rf")
    error(result.stderr)
  end
  assert(vim.uv.fs_rename(stage, dir))
end

vim.fn.mkdir(root, "p")
bootstrap("folke/lazy.nvim", "/lua/lazy/init.lua")
bootstrap("LazyVim/LazyVim", "/lua/lazyvim/plugins/init.lua")
if not mismatch() then
  return
end

print("Restoring Neovim plugins...")
local log = vim.fn.system({ vim.v.progpath, "--headless", "--cmd", "let g:dotfiles_install = 1", "+Lazy! restore", "+qa" })
assert(vim.v.shell_error == 0, log)
local failed = mismatch()
if failed then
  io.stderr:write(log)
  error("Plugin does not match lazy-lock.json: " .. failed)
end
