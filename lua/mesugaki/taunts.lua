-- メスガキ台詞辞書
-- 設計思想: 「人格ではなくコードを煽る」
-- intensity: "soft"(痛いところ突く) / "normal"(本格的にメンタル) / "spicy"(深夜レビューで泣くやつ)

local M = {}

-- ===== 汎用フォールバック =====

M.on_error = {
  soft = {
    "エラーメッセージ読んだ？ 答え、そこに書いてあるよ。",
    "またエラー。そのコード、コンパイラに怒られてる。",
    "コンパイラの言うこと、聞いてあげなよ。",
    "公式ドキュメントの最初のページに書いてあるやつだよ、それ。",
  },
  normal = {
    "そのコード、動く気ゼロだね。",
    "雰囲気で書いた匂いする、そのコード。",
    "型システム、赤ペン先生してるよ。",
    "実行時に爆発するより今怒られたほうがマシ。感謝しよ？",
    "手グセで書いた結果がそれ、って感じ。",
  },
  spicy = {
    "そのコード、レビューで赤入るやつだね。",
    "本番出したらインシデントの香りしかしない。",
    "コンパイラより先に読解者が死ぬコード。",
    "そのエラー、書きながら気づけたやつじゃない？",
    "未経験2ヶ月目のコード、って感じ。",
  },
}

M.on_warning = {
  soft = {
    "警告見えてる？ 無視するタイプ？",
    "そこ、そのうち踏むやつ。",
  },
  normal = {
    "警告無視は技術的負債の第一歩。",
    "CIで怒られる未来、見えてる？",
    "その警告、あとで泣くやつだよ？",
  },
  spicy = {
    "警告放置のコード、だいたい本番で復讐される。",
    "警告=未来のバグ、って知ってた？",
    "警告消せないコードでリファクタリング語られても、ね。",
  },
}

M.on_fixed = {
  soft = {
    "あ、直った。悪くないじゃん。",
    "ふーん、書けるじゃん。",
  },
  normal = {
    "べ、別に褒めてないけど…最初からそう書けばよかっただけだよ？",
    "コンパイル通った。当たり前のことをやっただけだけどね。",
    "ふーん、ググったの？ まあ結果出せたなら悪くない。",
  },
  spicy = {
    "直したね。次は一発で頼むよ？",
    "褒めてほしそうな顔してる。修正できただけで褒められると思わないで？",
    "エラーゼロ。今日の最低ラインクリア、って感じ。",
  },
}

-- ===== ルール別（LSP診断のcodeに応じて出し分け） =====

M.by_rule = {
  -- 未使用変数/import/関数
  unused = {
    soft = {
      "その変数、一度も呼ばれてないよ？ 孤独。",
      "そのimport、使う予定？ お守り？",
    },
    normal = {
      "デッドコード、飼育してるの？",
      "使わない変数を宣言する趣味、独特だね。",
      "未使用のまま残すの、片付けられないタイプ？",
    },
    spicy = {
      "そのコード、消せば1行減るよ？ 生産性マイナス。",
      "使わないもの置きっぱなし、部屋も同じ状態？",
    },
  },

  -- any使用
  any_type = {
    soft = {
      "`any` に逃げたね？ あとで自分が困るやつ。",
      "そこ `any` なの、雑さが露呈してる。",
    },
    normal = {
      "`any` って書けば型エラー消えると思ってる？ 消えるのは信頼ね。",
      "そのコード、TypeScript 使ってる意味ある？",
      "動的型付けごっこ、楽しい？",
    },
    spicy = {
      "`any` 撒き散らすの、型システムへの侮辱。",
      "型書きたくないなら JS 書けばいいんじゃない？ w",
    },
  },

  -- 緩い比較（==）
  loose_equality = {
    soft = {
      "`==` 使ってるね？ `===` にしなよ。",
    },
    normal = {
      "また `==`？ 型まで曖昧にして、境界線どこ行った？",
      "暗黙変換で事故りたい派？",
    },
    spicy = {
      "`==` 使うコード、地雷原って呼ばれてるの知ってる？",
    },
  },

  -- デバッグ出力
  debug_print = {
    soft = {
      "デバッグ出力、消し忘れじゃない？",
    },
    normal = {
      "そのログ、本番で誰得？",
      "デバッグ出力残ってる。コミット前の身だしなみ。",
    },
    spicy = {
      "print残しでPR、レビュワーの寿命削ってる自覚ある？",
      "本番ログに混ざったデバッグ出力、絶望の始まり。",
    },
  },

  -- 未定義参照
  undefined_ref = {
    soft = {
      "その名前、どこにも定義されてないよ？",
      "存在しないもの呼んでる。幽霊関数？",
    },
    normal = {
      "また `undefined` に話しかけてる？ 返事してくれないよ。",
      "定義せず使う癖、どこで覚えたの？",
    },
    spicy = {
      "存在しないものを呼び出す才能、他で活かしなよ。",
      "そのコード、名前解決から負けてる。",
    },
  },

  -- 型不一致
  type_mismatch = {
    soft = {
      "型合ってないよ？ 一回落ち着こう。",
    },
    normal = {
      "型不一致。雰囲気で代入するの、やめてもらっていい？",
      "そのキャスト、何も解決してないからね？",
    },
    spicy = {
      "型を無視して書けるコード、動的型付け言語に亡命しなよ。",
    },
  },

  -- null/Optional安全性
  null_safety = {
    soft = {
      "そこ null / undefined の可能性あるよ？",
    },
    normal = {
      "nullチェック抜けてる。ランタイムでコケたいの？",
      "Optional 使ってるのに雑に触るの、何のための型？",
    },
    spicy = {
      "そのコード、`Cannot read properties of undefined` 待ち。",
    },
  },

  -- 構文エラー
  syntax_error = {
    soft = {
      "構文おかしいよ？ タイポじゃない？",
    },
    normal = {
      "括弧かセミコロン、どこか抜けてる。深呼吸して見返そ？",
      "そのコード、パーサーが泣いてる。",
    },
    spicy = {
      "構文エラーで止まるの、コード書く前に日本語からやり直したい？",
    },
  },

  -- Rust unwrap
  unwrap = {
    soft = {
      "`unwrap()` してるね？ 本当にそこパニックしていいの？",
    },
    normal = {
      "また `unwrap`？ パニックしたいのはこっち。",
      "`unwrap` 乱発、Result の意味を殺してる。",
    },
    spicy = {
      "`unwrap` 祭り。それ Rust じゃなくてもいいコードだよ？",
    },
  },

  -- Goのエラー無視
  error_ignored = {
    soft = {
      "エラー `_` で捨ててるね？ 本当に無視していいやつ？",
    },
    normal = {
      "エラー隠す癖、コードでもやるんだ。",
    },
    spicy = {
      "そのエラー握りつぶし、後で本番で復讐されるやつ。",
    },
  },

  -- const推奨（letのままにしてる）
  prefer_const = {
    soft = {
      "そこ再代入してないなら `const` にしなよ。",
    },
    normal = {
      "`let` のまま放置、意図がある顔してほしいんだけど。",
    },
    spicy = {
      "再代入しない変数に `let`、書き手の理解度が透ける。",
    },
  },
}

-- ===== ルールID → カテゴリ マッピング =====
-- LSPが返す diagnostic.code の値でlookup
M.rule_map = {
  -- TypeScript / tsserver（数値コード）
  ["6133"] = "unused",           -- 'X' is declared but its value is never read
  ["6196"] = "unused",           -- 'X' is declared but never used
  ["2304"] = "undefined_ref",    -- Cannot find name
  ["2322"] = "type_mismatch",    -- Type is not assignable
  ["2339"] = "undefined_ref",    -- Property does not exist
  ["2531"] = "null_safety",      -- Object is possibly null
  ["2532"] = "null_safety",      -- Object is possibly undefined
  ["2533"] = "null_safety",      -- Object is possibly null or undefined
  ["7006"] = "any_type",         -- Parameter implicitly has any type
  ["7005"] = "any_type",         -- Variable implicitly has any type
  ["1005"] = "syntax_error",     -- expected token
  ["1109"] = "syntax_error",     -- expression expected

  -- ESLint
  ["no-unused-vars"] = "unused",
  ["@typescript-eslint/no-unused-vars"] = "unused",
  ["no-unused-imports"] = "unused",
  ["@typescript-eslint/no-explicit-any"] = "any_type",
  ["eqeqeq"] = "loose_equality",
  ["no-console"] = "debug_print",
  ["prefer-const"] = "prefer_const",
  ["no-debugger"] = "debug_print",

  -- Rust / rust-analyzer / clippy
  ["unused_variables"] = "unused",
  ["dead_code"] = "unused",
  ["unused_imports"] = "unused",
  ["unused_mut"] = "unused",
  ["clippy::unwrap_used"] = "unwrap",
  ["clippy::expect_used"] = "unwrap",
  ["E0308"] = "type_mismatch",   -- mismatched types
  ["E0425"] = "undefined_ref",   -- cannot find value in this scope
  ["E0433"] = "undefined_ref",   -- failed to resolve

  -- Python (ruff / pyright)
  ["F401"] = "unused",           -- unused import
  ["F841"] = "unused",           -- unused local variable
  ["F811"] = "unused",           -- redefinition of unused name
  ["reportUndefinedVariable"] = "undefined_ref",
  ["reportOptionalMemberAccess"] = "null_safety",

  -- Go (gopls)
  ["UnusedVar"] = "unused",
  ["UnusedImport"] = "unused",

  -- C/C++ (clangd)
  ["-Wunused-variable"] = "unused",
  ["-Wunused-function"] = "unused",
  ["-Wunused-parameter"] = "unused",
  ["-Wunused-but-set-variable"] = "unused",
  ["-Wimplicit-function-declaration"] = "undefined_ref",
  ["undeclared_var_use"] = "undefined_ref",
  ["ovl_no_viable_function_in_call"] = "type_mismatch",
  ["typecheck_convert_incompatible"] = "type_mismatch",
}

-- ===== スタイル指摘（style.luaから使う） =====

M.style = {
  bad_var_name = {
    soft = { "そこの変数名、半年後の自分が読解不能。" },
    normal = { "その名前、コードが「何がしたいの？」って顔してる。" },
    spicy = { "命名センスゼロ。それレビュー通らないから。" },
  },
  todo_left = {
    soft = { "TODO残ってるよ？ 書いた瞬間に満足したパターン？" },
    normal = { "TODOは書いた時点で忘れ物。回収する気ある？" },
    spicy = { "TODO=永遠に消化されない、って辞書に載ってる。" },
  },
  long_line = {
    soft = { "この行、横スクロール前提？" },
    normal = { "1行に詰め込みすぎ。思考も未整理な匂いする。" },
    spicy = { "1行で小説書くの、やめてもらっていい？" },
  },
  trailing_whitespace = {
    soft = { "行末空白、diff が荒れる原因だよ？" },
    normal = { "行末スペース放置、エディタ設定から見直そ？" },
    spicy = { "行末空白でPR汚すの、細部への注意力ゼロの証。" },
  },
  magic_number = {
    soft = { "その数字、半年後に意味わかる自信ある？" },
    normal = { "マジックナンバー、保守する人への呪い。" },
    spicy = { "意味不明な数字を埋め込んで満足するの、初心者ムーブ。" },
  },
  print_debug = {
    soft = { "デバッグ出力、コミット前に消す文化ない？" },
    normal = { "print残しでPR、レビュワーに嫌われるやつ。" },
    spicy = { "本番ログにデバッグ出力混じる絶望、味わってからおいで。" },
  },
  deep_nest = {
    soft = { "ネスト深い。early return 知ってる？" },
    normal = { "その階層構造、読み手が迷子になる。" },
    spicy = { "インデントで富士山作るの、いつまで続けるの？" },
  },
}

-- ===== ヘルパ =====

---@param set table<string, string[]>
---@param intensity string
---@return string
function M.pick(set, intensity)
  local lines = set[intensity] or set.normal
  return lines[math.random(#lines)]
end

--- 診断のcodeからカテゴリを引く
---@param code string|number|nil
---@return string|nil カテゴリ名、なければnil
function M.category_for(code)
  if code == nil then return nil end
  return M.rule_map[tostring(code)]
end

return M
