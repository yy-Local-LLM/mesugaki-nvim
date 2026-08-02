-- 保存時のスタイルチェック → vim.diagnostic として表示

local taunts = require("mesugaki.taunts")

local M = {}

local NAMESPACE = vim.api.nvim_create_namespace("mesugaki_style")

-- デバッグ出力とみなすパターン（言語横断で雑にカバー）
local DEBUG_PATTERNS = {
  "console%.log%s*%(",
  "console%.debug%s*%(",
  "printf%s*%(",
  "print%s*%(",
  "dbg!%s*%(",
  "println!%s*%(",
  "System%.out%.println",
  "puts%s+",
}

local BAD_NAMES = { "a", "b", "c", "x", "y", "tmp", "temp", "foo", "bar", "hoge", "piyo" }

local MAX_LINE_LEN = 120

--- 1ドキュメント分をチェックしてissueリストを返す
---@param bufnr integer
---@return table[] {lnum, col, end_col, rule, message}
local function collect_issues(bufnr, intensity)
  local issues = {}
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

  for i, line in ipairs(lines) do
    local lnum = i - 1

    -- 行末空白
    local trail_s, trail_e = line:find("%s+$")
    if trail_s and #line > 0 then
      table.insert(issues, {
        lnum = lnum,
        col = trail_s - 1,
        end_col = trail_e,
        rule = "trailing_whitespace",
        message = taunts.pick(taunts.style.trailing_whitespace, intensity),
      })
    end

    -- 長すぎる行
    if #line > MAX_LINE_LEN then
      table.insert(issues, {
        lnum = lnum,
        col = 0,
        end_col = #line,
        rule = "long_line",
        message = taunts.pick(taunts.style.long_line, intensity),
      })
    end

    -- TODO残し
    local todo_s = line:find("TODO")
    if todo_s then
      table.insert(issues, {
        lnum = lnum,
        col = todo_s - 1,
        end_col = todo_s + 3,
        rule = "todo_left",
        message = taunts.pick(taunts.style.todo_left, intensity),
      })
    end

    -- デバッグ出力
    for _, pat in ipairs(DEBUG_PATTERNS) do
      local s, e = line:find(pat)
      if s then
        table.insert(issues, {
          lnum = lnum,
          col = s - 1,
          end_col = e,
          rule = "print_debug",
          message = taunts.pick(taunts.style.print_debug, intensity),
        })
        break
      end
    end

    -- 悪い変数名（雑に「宣言っぽいキーワード + 名前」を拾う）
    for _, name in ipairs(BAD_NAMES) do
      -- let/const/var/local/int/auto などの後ろに続く単独の悪い名前
      local pat = "[%w_]+%s+(" .. name .. ")%s*[=:;,%)]"
      local s, e, captured = line:find(pat)
      if s and captured == name then
        table.insert(issues, {
          lnum = lnum,
          col = s - 1,
          end_col = e,
          rule = "bad_var_name",
          message = taunts.pick(taunts.style.bad_var_name, intensity),
        })
        break
      end
    end

    -- マジックナンバー（2桁以上の裸の数字、行頭コメントは除外）
    if not line:match("^%s*[#/%-][%-/]?") then
      local ms, me, num = line:find("(%d%d+)")
      if ms and num ~= "10" and num ~= "100" and num ~= "1000" then
        table.insert(issues, {
          lnum = lnum,
          col = ms - 1,
          end_col = me,
          rule = "magic_number",
          message = taunts.pick(taunts.style.magic_number, intensity),
        })
      end
    end
  end

  -- ネスト深さ（インデント幅ベース、雑）
  for i, line in ipairs(lines) do
    local indent = line:match("^(%s*)") or ""
    local depth
    if indent:find("\t") then
      depth = #indent
    else
      depth = math.floor(#indent / 2)
    end
    if depth >= 5 and line:match("%S") then
      table.insert(issues, {
        lnum = i - 1,
        col = 0,
        end_col = #line,
        rule = "deep_nest",
        message = taunts.pick(taunts.style.deep_nest, intensity),
      })
    end
  end

  -- ルールごとに最大3件まで
  local capped = {}
  local counts = {}
  for _, issue in ipairs(issues) do
    counts[issue.rule] = (counts[issue.rule] or 0) + 1
    if counts[issue.rule] <= 3 then
      table.insert(capped, issue)
    end
  end

  return capped
end

--- バッファをチェックして診断をセット
---@param bufnr integer
---@param cfg table
function M.check_buffer(bufnr, cfg)
  if not cfg.enabled or not cfg.style_check then
    vim.diagnostic.reset(NAMESPACE, bufnr)
    return
  end

  local issues = collect_issues(bufnr, cfg.intensity)
  local diagnostics = {}
  for _, issue in ipairs(issues) do
    table.insert(diagnostics, {
      lnum = issue.lnum,
      col = issue.col,
      end_col = issue.end_col,
      severity = vim.diagnostic.severity.HINT,
      source = "mesugaki",
      message = "[メスガキ先生] " .. issue.message,
      code = issue.rule,
    })
  end

  vim.diagnostic.set(NAMESPACE, bufnr, diagnostics)
end

function M.setup(cfg)
  local group = vim.api.nvim_create_augroup("MesugakiStyle", { clear = true })
  vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
    group = group,
    callback = function(args)
      M.check_buffer(args.buf, cfg)
    end,
  })
end

return M
