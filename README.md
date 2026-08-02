# mesugaki.nvim

コード書いてる横で煽ってくるNeovimプラグイン。LSP診断（`vim.diagnostic`）を監視して、
エラー出したら煽り通知、直したらツンデレで褒める。保存時には雑な書き方にも文句をつけてくる。

言語を問わずLSPが動いてればエラー監視は効く。スタイルチェックは正規表現ベースの汎用ルールなので
C/C++/Rust/Go/Python/JS等どれでもある程度反応する。

## 何ができるの

- **エラー監視**: LSPのエラー・警告が増えると煽り通知（`vim.notify`）
- **直したら褒める**: エラーが全部消えるとツンデレで一言
- **スタイル指摘**: 保存時にバッファをチェックして `vim.diagnostic` として表示
  - 悪い変数名（`a`, `tmp`, `foo`, `hoge` 等）
  - `TODO` 残し
  - デバッグ出力残し（`console.log` / `printf` / `println!` / `dbg!` / `puts` 等）
  - 行末の余計な空白
  - 長すぎる行（120文字超）
  - マジックナンバー
  - 深すぎるネスト（5階層以上）

## インストール

### lazy.nvim

```lua
{
  dir = "~/path/to/mesugaki-nvim", -- ローカルに置く場合
  -- または自分のGitHubに上げたら:
  -- "yourname/mesugaki.nvim",
  config = function()
    require("mesugaki").setup({
      enabled = true,
      intensity = "normal", -- "soft" | "normal" | "spicy"
      style_check = true,
    })
  end,
}
```

### packer.nvim

```lua
use({
  "~/path/to/mesugaki-nvim",
  config = function()
    require("mesugaki").setup()
  end,
})
```

## 設定項目

```lua
require("mesugaki").setup({
  enabled = true,       -- 全体の有効/無効
  intensity = "normal", -- 煽りの強さ: soft / normal / spicy
  style_check = true,   -- スタイルチェックの有効/無効
})
```

## コマンド

| コマンド | 内容 |
|---|---|
| `:MesugakiToggle` | 有効/無効切り替え |
| `:MesugakiIntensity soft\|normal\|spicy` | 煽りの強さ変更 |
| `:MesugakiPraise` | 無理やり褒めてもらう |

## 動作確認（プラグインマネージャ経由せず直接試す）

```bash
nvim --cmd "set rtp+=/path/to/mesugaki-nvim" -c "lua require('mesugaki').setup()"
```

適当なファイルでわざと `local tmp = 42` とか書いて `:w` すると、
下に波線が引かれて `vim.diagnostic` として指摘が出るはず（`:lua vim.diagnostic.open_float()` で内容確認）。

LSPが入ってる言語ならエラー出した時に `vim.notify` で通知が飛んでくる。
`:messages` でも履歴確認できる。

## 拡張のヒント

- 台詞は `lua/mesugaki/taunts.lua`
- スタイルルールは `lua/mesugaki/style.lua` の `collect_issues()`
- 通知の見た目を変えたいなら `vim.notify` を [nvim-notify](https://github.com/rcarriga/nvim-notify) とかに差し替えると映える
