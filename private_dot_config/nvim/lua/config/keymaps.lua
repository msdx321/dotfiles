-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Without wrap, Neovim scrolls sideways even when every visible line fits.
local function fits(win)
  local info = vim.fn.getwininfo(win)[1]
  if not info or info.leftcol > 0 then
    return false
  end
  local width = info.width - info.textoff
  for lnum = info.topline, info.botline do
    if vim.fn.virtcol({ lnum, "$" }, false, win) - 1 > width then
      return false
    end
  end
  return true
end

for _, key in ipairs({ "<ScrollWheelLeft>", "<ScrollWheelRight>" }) do
  vim.keymap.set({ "n", "x", "i" }, key, function()
    return fits(vim.fn.getmousepos().winid) and "" or key
  end, { expr = true })
end
