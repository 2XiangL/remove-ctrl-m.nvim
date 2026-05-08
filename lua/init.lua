-- lua/remove-ctrl-m/init.lua

local M = {}

local defaults = {
  command = "RemoveCtrlM",
}

function M.remove_ctrl_m(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  if not vim.api.nvim_buf_is_valid(bufnr) then
    vim.notify("Invalid buffer", vim.log.levels.ERROR)
    return
  end

  if not vim.bo[bufnr].modifiable then
    vim.notify("Current buffer is not modifiable", vim.log.levels.WARN)
    return
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

  local changed = false
  local count = 0

  for i, line in ipairs(lines) do
    local new_line, n = line:gsub("\r", "")

    if n > 0 then
      lines[i] = new_line
      count = count + n
      changed = true
    end
  end

  if not changed then
    vim.notify("No ^M characters found in current buffer", vim.log.levels.INFO)
    return
  end

  local view = vim.fn.winsaveview()

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)

  vim.fn.winrestview(view)

  vim.notify("Removed " .. count .. " ^M character(s)", vim.log.levels.INFO)
end

function M.setup(opts)
  opts = vim.tbl_deep_extend("force", defaults, opts or {})

  vim.api.nvim_create_user_command(opts.command, function()
    M.remove_ctrl_m(0)
  end, {
    desc = "Remove all ^M / \\r characters from current buffer",
    force = true,
  })
end

return M
