-- LSP診断（vim.diagnostic）を監視して煽り通知を出す
-- 新規発生した診断のcodeを見て、該当カテゴリの台詞を優先的に選ぶ

local taunts = require("mesugaki.taunts")

local M = {}

-- bufnr -> 直近のエラー数
local last_error_count = {}
-- bufnr -> 前回時点の診断シグネチャセット
local last_diag_signatures = {}

local last_notify_at = 0
local NOTIFY_COOLDOWN_MS = 8000

local function now_ms()
  return vim.loop.now()
end

local function notify(msg, level)
  local t = now_ms()
  if t - last_notify_at < NOTIFY_COOLDOWN_MS then
    return
  end
  last_notify_at = t
  vim.notify(msg, level or vim.log.levels.INFO, { title = "メスガキ先生" })
end

--- 診断ごとにユニークなシグネチャを作る（前回との差分検出用）
local function make_sig(d)
  return string.format(
    "%s|%d|%d|%s",
    tostring(d.code or ""),
    d.lnum or 0,
    d.col or 0,
    d.message or ""
  )
end

--- 新規診断の中からランダムに1つ選び、対応する台詞を返す
---@param new_diags table[] 新規発生した診断のリスト
---@param intensity string
---@return string|nil, integer  メッセージとログレベル
local function build_message(new_diags, intensity)
  -- ERROR > WARN の順で候補にする
  local error_new, warn_new = {}, {}
  for _, d in ipairs(new_diags) do
    if d.severity == vim.diagnostic.severity.ERROR then
      table.insert(error_new, d)
    elseif d.severity == vim.diagnostic.severity.WARN then
      table.insert(warn_new, d)
    end
  end

  local target, level
  if #error_new > 0 then
    target = error_new[math.random(#error_new)]
    level = vim.log.levels.WARN
  elseif #warn_new > 0 then
    -- 警告の新規発生は頻度控えめ（33%だけ通知）
    if math.random() >= 0.33 then
      return nil, nil
    end
    target = warn_new[math.random(#warn_new)]
    level = vim.log.levels.INFO
  else
    return nil, nil
  end

  -- ルール別台詞を優先
  local category = taunts.category_for(target.code)
  if category and taunts.by_rule[category] then
    return taunts.pick(taunts.by_rule[category], intensity), level
  end

  -- フォールバック
  if target.severity == vim.diagnostic.severity.ERROR then
    return taunts.pick(taunts.on_error, intensity), level
  else
    return taunts.pick(taunts.on_warning, intensity), level
  end
end

---@param cfg table setup()で渡された設定
function M.on_diagnostic_changed(cfg)
  if not cfg.enabled then
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local diags = vim.diagnostic.get(bufnr)

  -- 自分の指摘は除外
  local external = {}
  for _, d in ipairs(diags) do
    if d.source ~= "mesugaki" then
      table.insert(external, d)
    end
  end

  -- 前回との差分を取って新規発生した診断を抽出
  local prev_sigs = last_diag_signatures[bufnr] or {}
  local current_sigs = {}
  local new_diags = {}
  for _, d in ipairs(external) do
    local sig = make_sig(d)
    current_sigs[sig] = true
    if not prev_sigs[sig] then
      table.insert(new_diags, d)
    end
  end
  last_diag_signatures[bufnr] = current_sigs

  -- エラー数の増減を集計
  local error_count = 0
  for _, d in ipairs(external) do
    if d.severity == vim.diagnostic.severity.ERROR then
      error_count = error_count + 1
    end
  end
  local prev_error_count = last_error_count[bufnr] or 0
  last_error_count[bufnr] = error_count

  -- ゼロになった → 褒める（ツンデレ）
  if error_count == 0 and prev_error_count > 0 then
    notify(taunts.pick(taunts.on_fixed, cfg.intensity), vim.log.levels.INFO)
    return
  end

  -- 新規診断あり → ルール別台詞を選択
  if #new_diags > 0 then
    local msg, level = build_message(new_diags, cfg.intensity)
    if msg then
      notify(msg, level)
    end
  end
end

function M.setup(cfg)
  local group = vim.api.nvim_create_augroup("MesugakiDiagnostics", { clear = true })
  vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function()
      M.on_diagnostic_changed(cfg)
    end,
  })
end

return M
