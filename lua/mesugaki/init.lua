-- mesugaki.nvim エントリポイント

local diagnostics = require("mesugaki.diagnostics")
local style = require("mesugaki.style")
local taunts = require("mesugaki.taunts")

local M = {}

---@class MesugakiConfig
---@field enabled boolean
---@field intensity "soft"|"normal"|"spicy"
---@field style_check boolean
local default_config = {
  enabled = true,
  intensity = "normal",
  style_check = true,
}

M.config = vim.deepcopy(default_config)

---@param opts MesugakiConfig|nil
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", vim.deepcopy(default_config), opts or {})

  diagnostics.setup(M.config)
  style.setup(M.config)

  -- 起動時に今開いてるバッファもチェック
  vim.schedule(function()
    local bufnr = vim.api.nvim_get_current_buf()
    style.check_buffer(bufnr, M.config)
  end)

  vim.api.nvim_create_user_command("MesugakiToggle", function()
    M.config.enabled = not M.config.enabled
    if M.config.enabled then
      vim.notify("またサボりですかぁ？…じゃなくて、起動しました", vim.log.levels.INFO, { title = "メスガキ先生" })
    else
      vim.notify("ふん、静かにしてあげます", vim.log.levels.INFO, { title = "メスガキ先生" })
      vim.diagnostic.reset(vim.api.nvim_create_namespace("mesugaki_style"))
    end
  end, {})

  vim.api.nvim_create_user_command("MesugakiIntensity", function(cmd_opts)
    local level = cmd_opts.args
    if level == "soft" or level == "normal" or level == "spicy" then
      M.config.intensity = level
      vim.notify("強さを " .. level .. " にしました", vim.log.levels.INFO, { title = "メスガキ先生" })
    else
      vim.notify("soft/normal/spicy のどれかにしてください", vim.log.levels.WARN, { title = "メスガキ先生" })
    end
  end, { nargs = 1, complete = function()
    return { "soft", "normal", "spicy" }
  end })

  vim.api.nvim_create_user_command("MesugakiPraise", function()
    vim.notify(taunts.pick(taunts.on_fixed, M.config.intensity), vim.log.levels.INFO, { title = "メスガキ先生" })
  end, {})
end

return M
