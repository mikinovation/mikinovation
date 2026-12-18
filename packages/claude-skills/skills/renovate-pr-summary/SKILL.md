---
name: renovate-pr-summary
description: Renovate が作成した open な依存更新 PR をすべて調べ、更新されるライブラリやパッケージの新機能、パフォーマンス改善、バグ修正、脆弱性の修正、破壊的変更と、リポジトリ内のプロダクトやツールへの影響を影響度（高・中・低）付きでまとめ、新機能や API の追加、バグ修正を活かした機能追加、パフォーマンス改善、リファクタの案があれば添えて、各 PR にコメントするスキル。PR 番号を渡すとその PR だけを扱う。あわせて、Renovate が監視していない手動ピンの依存（dotfiles の nix パッケージと prisma エンジン）に新しい版が出ていないかを調べ、報告に添える。マージするかどうかは開発者が判断するため、マージや承認、マージの可否の判定は行わない。「Renovate の PR をまとめて」「依存更新の内容をコメントして」「監視外の依存に新しい版が出ていないか確認して」「renovate pr summary」「/renovate-pr-summary」などで使用。Renovate 以外の PR、依存の更新そのもの、PR のマージには使わない。
---

# renovate-pr-summary: Renovate PR の更新内容まとめスキル

Renovate が作成した依存更新の PR を読み、更新されるパッケージごとの変更内容と、リポジトリ内のプロダクトやツールへの影響を調べて、PR にコメントする。目的は、開発者がマージするかどうかを判断する材料をそろえることである。

このスキルは判断材料を集めて示すだけで、判断はしない。PR のマージ、承認（Approve）、変更要求（Request changes）、クローズは行わない。コメントにも「マージしてよい」「マージすべきでない」といった結論は書かない。影響度は、確かめる手間の目安として付けるものであり、マージの可否を表さない。

更新で使えるようになる新機能や API、バグ修正を活かして、プロダクトに機能を足す案、速くする案、コードを整理する案があれば、コメントで提案する。提案はマージの可否とは別のもので、実装はしない。

Renovate は `renovate.json` の管理対象しか見ない。上流のバージョンとハッシュを手で書いているパッケージは PR が立たないまま古くなるため、このスキルでは PR の調査とあわせてそれらの現行値と上流の最新版を比べ、差分を報告に添える。比べるだけで、更新そのものは行わない。

## 手順

GitHub の操作は `gh` で書いているが、`gh` が使えない環境（未認証など）では、GitHub MCP サーバーのツール（`mcp__github__*`）など同じ操作ができる手段で代える。サブエージェントにもそう伝える。

### 1. 対象の PR と言語を決める

```bash
REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
```

`$ARGUMENTS` に PR 番号か URL があれば、それだけを対象とする。複数あれば、すべてを対象とする。作成者が Renovate（`renovate[bot]` や `app/renovate`）でない PR があれば、続けてよいかを `AskUserQuestion` で確かめる。

`$ARGUMENTS` に PR がなければ、Renovate が作成した open な PR をすべて対象とする。

```bash
gh pr list --author "app/renovate" --state open --limit 100 \
  --json number,title,url,headRefOid,labels
```

0件なら、その旨を伝えて手順4へ進む。

`$ARGUMENTS` で言語が指定されていれば（例: `en`, `English`）、その言語でコメントを書く。指定がなければ日本語で書く。確定した値を `LANGUAGE` とする。

### 2. 調査済みの PR を除く

このスキルのコメントには、先頭に `<!-- renovate-pr-summary head=<コミットSHA> -->` の目印を付ける。SHA は、調査したときの PR のブランチの最新コミット（`headRefOid`）である。

対象の PR ごとに目印の付いた既存のコメントを探し、目印の SHA と PR の現在の `headRefOid` を比べる。

```bash
gh api "repos/$REPO/issues/$PR/comments" --paginate \
  --jq '.[] | select(.body | startswith("<!-- renovate-pr-summary")) | {id, body: (.body | split("\n")[0])}' \
  | tail -n 1
```

- 既存のコメントがない: 調査する
- SHA が現在の `headRefOid` と同じ: 調査済みとしてスキップする
- SHA が現在の `headRefOid` と違う: Renovate が更新後の版を上げて push し直したため、調べ直してコメントを書き換える。コメントの `id` を控えておく

スキップした PR は、手順5で番号とタイトルを示す。調査する PR が0件なら、その旨を伝えて手順4へ進む。

### 3. PR ごとにサブエージェントを起動する

下書きの置き場所を作る。

```bash
WORK=$(mktemp -d)
```

調査する PR ごとに、`Agent` ツールで `general-purpose` のサブエージェントを1つずつ起動する。調査からコメントの投稿までを、そのサブエージェントに任せる。件数に上限は設けず、すべてのサブエージェントを1つのメッセージでまとめて起動し、並列に動かす。

各サブエージェントへのプロンプトには、次をすべて含める。サブエージェントはこのスキルを読めないため、手順は本文をそのまま貼る。

- 下の「PR ごとの調査手順」節の全文
- `REPO`、PR 番号、PR の現在の `headRefOid`、`LANGUAGE`
- 下書きの出力先 `$WORK/pr-<PR番号>.md`
- 手順2で見つけた既存のコメントの `id`。なければ「なし」
- コメントするのは担当の PR だけとし、マージ、承認、ブランチの checkout、ファイルの変更は行わないこと

### 4. Renovate が監視していない依存を確認する

手順3のサブエージェントと並行して、手で版を固定している依存を確認する。対象は次のとおりで、作業ディレクトリは `packages/dotfiles` とする。

| 依存 | 定義ファイル | 上流 | 更新手段 |
|------|------|------|------|
| herdr | `nix/pkgs/herdr.nix` | GitHub Releases `herdrdev/herdr` | 手動 |
| apm | `nix/pkgs/apm.nix` | GitHub Releases `microsoft/apm` | 手動 |
| headroom | `nix/pkgs/headroom.nix` | PyPI `headroom-ai` の wheel | 手動 |
| yomiyasu | `nix/pkgs/yomiyasu.nix` | GitHub `nanaism/yomiyasu` の main | 手動 |
| prisma エンジン | `nix/programs/database/default.nix` | binaries.prisma.sh | 手動 |
| claude-code, chrome-devtools-mcp, difit, pi-coding-agent, vue-language-server, vue-typescript-plugin, tanteki | `nix/pkgs/*.nix` | npm レジストリ、GitHub | nix-npm-update スキル |

flake の入力（nixpkgs、home-manager、スキル集のリポジトリなど）と Neovim プラグインは Renovate が見ているため、ここでは扱わない。

現行値を読む。

```bash
cd "$(git rev-parse --show-toplevel)/packages/dotfiles"
grep -H 'version = "' nix/pkgs/{herdr,apm,headroom}.nix
grep -nE 'version = "|rev = "' nix/pkgs/yomiyasu.nix
grep -nE 'prismaEngineCommit = |version = "' nix/programs/database/default.nix
grep -H 'version = "' nix/pkgs/{claude-code,chrome-devtools-mcp,difit,pi-coding-agent,vue-language-server,vue-typescript-plugin}.nix
grep -nE 'version = "|rev = "' nix/pkgs/tanteki.nix
```

上流の最新版を並列で取得する。`gh` が使えない環境では GitHub MCP サーバーのツールで代える。

```bash
S=$(mktemp -d)
gh api repos/herdrdev/herdr/releases/latest --jq .tag_name > "$S/herdr.txt" &
gh api repos/microsoft/apm/releases/latest --jq .tag_name > "$S/apm.txt" &
curl -s https://pypi.org/pypi/headroom-ai/json | jq -r .info.version > "$S/headroom.txt" &
git ls-remote https://github.com/nanaism/yomiyasu.git refs/heads/main > "$S/yomiyasu.txt" &
npm view @prisma/engines-version version > "$S/prisma.txt" &
npm view @anthropic-ai/claude-code version > "$S/claude-code.txt" &
npm view chrome-devtools-mcp version > "$S/chrome-devtools-mcp.txt" &
npm view difit version > "$S/difit.txt" &
npm view @mariozechner/pi-coding-agent version > "$S/pi-coding-agent.txt" &
npm view @vue/language-server version > "$S/vue-language-server.txt" &
npm view @vue/typescript-plugin version > "$S/vue-typescript-plugin.txt" &
git ls-remote https://github.com/iwasa-kosui/tanteki.git refs/heads/main > "$S/tanteki.txt" &
wait
for f in "$S"/*.txt; do echo "$(basename "$f" .txt): $(cat "$f")"; done
```

読み取りの注意:

- yomiyasu と tanteki の `version` は `0-unstable-<日付>` なので、比べるのは `rev` と `git ls-remote` が返すコミットである。
- prisma エンジンは `prismaEngineCommit` でコミットを固定している。`@prisma/engines-version` の版は `<prisma の版>-<連番>.<コミット>` の形なので、サフィックスのコミットと比べる。エンジンは prisma 本体の版に合わせるものなので、最新がそのまま正しいとは限らない。差分があることだけを示す。
- headroom は wheel の URL にハッシュ付きのパスが入る。新しい版があれば、URL も取り直す必要があることを書き添える。

差分があったものは手順5の二つ目の表に出す。更新は行わない。PR やコミットも作らない。

### 5. 結果を一覧で報告する

すべてのサブエージェントの結果を集めて、一覧を示す。調査した PR が0件だった場合は、この一覧を省いて手順4の結果だけを示す。

| PR | タイトル | 影響度 | 影響するプロダクト・ツール | 脆弱性の修正 | 破壊的変更 | 活用の提案 | CI | コメント |
|------|------|------|------|------|------|------|------|------|

影響度が高いものから並べる。コメントの列には、投稿または書き換えたコメントの URL を入れる。

一覧の下に、手順2でスキップした PR と、失敗した PR を挙げる。失敗した PR には、サブエージェントが返した理由と、どこまで進んだか（下書きを書き出せたか、コメントできたか）を書く。エラーが発生した場合はエラーメッセージを表示し、原因を説明する。

続けて、手順4で差分があった依存を示す。差分がなければ、確認した件数だけを1行で書く。

| 依存 | 現行 | 上流の最新 | 更新手段 |
|------|------|------|------|

取得に失敗した依存は、理由とともにこの表の下に挙げる。

## PR ごとの調査手順

この節は、手順3でサブエージェントに渡す。1つの PR について調べ、コメントの下書きを出力先に書き出して PR にコメントし、結果を返す。

### A. PR を読む

```bash
gh pr view "$PR" --repo "$REPO" --json number,title,body,labels,files,headRefOid,baseRefName,url
gh pr diff "$PR" --repo "$REPO"
```

本文と差分から、更新されるパッケージごとに次を控える。本文と差分が食い違う場合は、差分を正とする。

| 項目 | 例 |
|------|------|
| パッケージ名 | `secretlint`, `folke/lazy.nvim`, flake 入力 `nixpkgs` |
| 種類（datasource） | npm, github-tags, git-refs, nix flake 入力 |
| 現行 → 更新後 | `9.0.0` → `10.1.0`、コミットハッシュ同士など |
| 更新の種別 | major / minor / patch / digest / lockFileMaintenance |
| 変更されたファイル | `packages/dotfiles/package.json`, `packages/dotfiles/nix/flake.lock` など |
| ソースリポジトリ | `https://github.com/<owner>/<repo>` |

ソースリポジトリは、Renovate の本文の表にあるリンクを使う。なければ npm なら `npm view <pkg> repository.url`、flake 入力なら `flake.lock` の `owner`/`repo` から求める。

lockFileMaintenance や flake の lock 更新では、`flake.lock` や `package-lock.json` の差分から、版が変わった入力と直接依存をすべて拾う。間接依存は、脆弱性の修正に関係するものだけを扱う。

### B. パッケージごとに変更内容を集める

更新前から更新後までの間に含まれる変更をすべて集める。最新のリリースだけを見て済ませない。たとえば `1.2.0` → `1.5.0` なら、`1.3.0`、`1.4.0`、`1.5.0` のリリースノートを読む。

情報源は次の順で使う。更新範囲のすべての版について変更点が分かったら、残りの情報源は省いてよい。

1. Renovate の PR 本文の「Release Notes」節。長い場合は途中で切られているので、切られていたら次の情報源で補う
2. GitHub Releases

   ```bash
   gh api "repos/<owner>/<repo>/releases" --paginate \
     --jq '.[] | {tag_name, name, published_at, html_url, body}'
   ```

3. リポジトリの `CHANGELOG.md`、`CHANGES.md`、`HISTORY.md`、`NEWS.md` など

   ```bash
   gh api "repos/<owner>/<repo>/contents/CHANGELOG.md" --jq .content | base64 -d
   ```

   モノレポでは、パッケージのディレクトリ配下（例: `packages/<name>/CHANGELOG.md`）にあることが多い。
4. コミット比較。タグのない digest 更新（Neovim プラグイン、`lazy.nvim`、flake 入力など）や、リリースノートのないパッケージで使う

   ```bash
   gh api "repos/<owner>/<repo>/compare/<old>...<new>" \
     --jq '{total_commits, commits: [.commits[] | {sha: .sha[0:7], message: (.commit.message | split("\n")[0])}]}'
   ```

   コミット数が多い場合は、`feat`、`fix`、`perf`、`breaking`、`BREAKING CHANGE`、`!:`、`security`、`deprecat` を含むものを優先して読む。

どの情報源でも情報が得られなかったパッケージは、「変更内容を確認できなかった」と書く。推測で補わない。

### C. 脆弱性の修正を調べる

PR のタイトルに `[SECURITY]` があるか、ラベルに `security` がある場合は、Renovate が脆弱性の修正として作った PR である。本文にあるアドバイザリの内容をそのまま使う。

それ以外でも、更新前の版にあり更新後の版にない脆弱性を探す。OSV に更新前と更新後の版を問い合わせ、更新前にだけ出るものを「この更新で修正される脆弱性」、更新後にも出るものを「更新後も残る脆弱性」とする。`osv` の引数は ecosystem（`npm`、`PyPI`、`crates.io`、`Go` など）、パッケージ名、版の順である。

```bash
osv() {
  curl -sS https://api.osv.dev/v1/query \
    -d "$(jq -n --arg e "$1" --arg n "$2" --arg v "$3" '{package: {ecosystem: $e, name: $n}, version: $v}')" \
    | jq -r '.vulns // [] | .[] | .id'
}
comm -23 <(osv npm <pkg> <old> | sort) <(osv npm <pkg> <new> | sort)
osv npm <pkg> <new>
```

OSV に接続できない場合、npm のパッケージは npm registry の bulk advisory API で代える。

```bash
npm_advisories() {
  curl -sS https://registry.npmjs.org/-/npm/v1/security/advisories/bulk \
    -H 'content-type: application/json' \
    -d "$(jq -n --arg n "$1" --arg v "$2" '{($n): [$v]}')" \
    | jq -r '.[]? | .[] | "\(.id) \(.severity) \(.title) \(.url)"'
}
```

どの情報源で確かめたかと、確かめられなかった情報源を控え、コメントの情報源に書く。

GitHub のアドバイザリも併せて確認してよい。

```bash
gh api "/advisories?ecosystem=npm&affects=<pkg>@<old>" \
  --jq '.[] | {ghsa_id, cve_id, severity, summary, html_url, vulnerabilities}'
```

OSV で版を問い合わせられないもの（Neovim プラグイン、flake 入力などのコミット指定）は、B で集めたリリースノートやコミットのうち、`security`、`CVE-`、`GHSA-`、`vulnerability` を含むものだけを扱う。

修正される脆弱性と、更新後の版にも残る脆弱性について、ID（CVE / GHSA）、深刻度、概要、リンクを控える。

### D. プロダクトやツールへの影響を調べる

#### D.1. 影響するプロダクト・ツールを特定する

A で控えた変更されたファイルから、その依存を使うプロダクトやツールを特定する。マニフェスト（`package.json`、`flake.lock`、`Cargo.toml` など）があるディレクトリと、その最寄りの `README.md`、`AGENTS.md`、`CLAUDE.md` から、何のプロダクトやツールかを読み取る。

たとえば mikinovation/mikinovation では、変更されたファイルから次のプロダクト・ツールを特定する。

| 変更されたファイル | プロダクト・ツール |
|------|------|
| `packages/dotfiles/package.json` | dotfiles の開発用ツール（secretlint） |
| `packages/dotfiles/nix/flake.lock` | dotfiles で配布する環境全体（home-manager で入れる各プログラム） |
| `packages/dotfiles/nix/programs/<name>/` 配下 | そのプログラム（Neovim、zsh など） |
| `packages/dotfiles/nix/pkgs/<name>.nix` | そのパッケージ（claude-code、difit など） |
| `.github/workflows/` 配下 | CI |

flake 入力の更新では、その入力を参照している `.nix` ファイルを `git grep` で探し、そこで設定しているプログラムを影響先とする。`nixpkgs` の更新では、`home.packages` や `programs.*` で入れているもののうち、版が上がるものを主な影響先とする。

#### D.2. 依存の位置づけを確かめる

影響するプロダクト・ツールごとに、その依存がどう使われるかを控える。

- 実行時に使われる（`dependencies`、配布されるプログラム本体など）か、開発時だけ使われる（`devDependencies`、lint、テスト、ビルドツールなど）か
- プロダクトの利用者に届くか、開発者の手元や CI だけで使われるか

#### D.3. 使用箇所を確かめる

破壊的変更、非推奨化、既定値や動作の変更があったパッケージについて、リポジトリ内での使われ方を調べる。

```bash
git grep -n "<パッケージ名や該当API名・設定項目名・CLIオプション>"
```

変更された API や設定項目、CLI オプションをリポジトリが使っているかを確かめ、使っている箇所をファイルパスと行番号で控える。使っていなければ「該当箇所なし」と控える。確かめられるのは文字列で検索できる範囲だけであり、そう書く。

Node.js などの対応環境の要件が変わった場合は、リポジトリで使っている版（`.nvmrc`、`engines`、`.nix` で指定している版、CI の設定など）が新しい要件を満たすかを確かめる。

#### D.4. 利用者から見える変化をまとめる

B で集めた変更のうち、D.3 で使用箇所に当たったものと、プロダクトやツールの動作が変わるもの（新しい既定値、表示や出力の変化、速度の改善など）を、影響するプロダクト・ツールごとにまとめる。リリースノートにない効果（「速くなるはず」など）は書かない。

#### D.5. CI の結果を確かめる

```bash
gh pr checks "$PR" --repo "$REPO"
```

成功、失敗、実行中のどれかを控える。失敗したチェックは、名前とリンク、どのプロダクト・ツールのチェックかを控える。原因がログから読めれば、その要約も控える。

失敗したチェックごとに、この更新と関係があるかを決める。まず一時的かどうかを判定し、一時的でないものだけを関係あり・関係なしに振り分ける。

- 一時的: 依存の取得やインストールの段階で失敗し、原因がパッケージの内容ではなく、公開からの経過時間、ネットワーク、レジストリ、ランナーの環境にあるもの。`ERR_PNPM_MINIMUM_RELEASE_AGE_VIOLATION`、`EXDEV`、タイムアウト、レート制限、レジストリの 5xx などが当たる。エラーに更新対象のパッケージ名が出ていても、原因が公開からの経過時間なら一時的とする
- 関係あり: 影響するプロダクト・ツールの lint、テスト、ビルド、型検査などのチェックと、`renovate/artifacts` ステータス。ログの原因が更新と無関係だと読み取れない限り、関係ありとする
- 関係なし: 依存を使わないチェックで、原因が更新と無関係だとログから読み取れるもの。たとえば PR の担当者を割り当てるワークフローが `Assigning agents is not supported with GitHub App installation tokens.` で失敗している場合

一時的とした失敗があれば、そのジョブが lint、テスト、ビルド、型検査をどこまで実行したかを控える。インストールの段階で止まっていれば、更新後のこれらは一度も走っていない。更新後の検証が済んでいないことを、失敗とは別に控える。

Renovate が `Artifact update problem` のコメントを付けている場合や、`renovate/artifacts` が失敗している場合は、ロックファイルなどの更新に失敗している。差分でロックファイルの版が上がっているかを確かめ、更新されていないファイルと失敗の理由を控える。

影響するプロダクト・ツールの lint、テスト、ビルドを実行する CI がなければ、そう控える。

#### D.6. 活用の提案を考える

この節は、次のどちらかに当てはまる場合だけ行う。どちらにも当てはまらなければ、調べずに「提案なし」と控える。minor・patch の更新で、新機能も API の追加も、回避策を不要にするバグ修正もない場合は、探しても提案が成立しない。

- major 更新のパッケージがある
- B で集めた変更に、新機能、API の追加、新しいオプションか設定項目、リポジトリの回避策を不要にするバグ修正がある

B で集めた新機能、API の追加、バグ修正、パフォーマンス改善のうち、リポジトリで活かせるものを探し、提案にまとめる。提案は次の4種類とする。

| 種類 | 当てはまるもの |
|------|------|
| 機能追加 | 新しい機能や API を使うと、プロダクトやツールの利用者に新しい機能を届けられる |
| パフォーマンス改善 | 新しい設定、API、オプションを使うと、速度、メモリ使用量、バンドルサイズ、ビルド時間などが改善する。既定で有効になる改善は更新するだけで効くため提案にせず、リポジトリ側で設定やコードを変える必要があるものだけを扱う |
| リファクタ | 自前の実装、冗長な書き方、非推奨になった書き方を、新しい API や機能で置き換えられる |
| 回避策の削除 | バグ修正によって、リポジトリにある回避策（ワークアラウンド、無効にした設定、`TODO`・`FIXME`・`HACK` のコメントなど）が要らなくなる |

パフォーマンス改善、リファクタ、回避策の削除は、設定や置き換え、削除の対象になる箇所を `git grep` で探す。パッケージ名や関係する API 名、設定項目名、修正された Issue の番号や URL で検索する。

```bash
git grep -n -i -E "<パッケージ名|API名|Issue番号>"
git grep -n -E "TODO|FIXME|HACK|workaround" -- <影響するプロダクト・ツールのディレクトリ>
```

機能追加は、影響するプロダクト・ツールの README、PRD や設計書などのドキュメント、既存のコードから、その機能が役に立つ場面があるかを確かめる。

提案ごとに、次をすべて控える。

- 種類と、何をするか（1行）
- 根拠になった変更と、リリースノートなどへのリンク
- 対象の箇所（ファイルパスと行番号）。機能追加で対象の箇所がなければ、追加先のプロダクト・ツールを書く
- 変更の大きさの目安: 小（1ファイルで数行）、中（数ファイル）、大（設計の判断が要る）

根拠のリンクと、対象の箇所か追加先のどちらかがそろうものだけを提案とする。リリースノートにない効果や、リポジトリで当てはまる箇所のない一般論は書かない。提案は、役に立つ度合いが大きいものから5件までとする。見つからなければ「提案なし」と控える。

提案は影響度を決める理由にしない。

### E. 変更を分類する

B〜D で集めた変更を、パッケージごとに次の分類に振り分ける。1つの変更は最もよく当てはまる1つの分類にだけ入れる。

| 分類 | 入れるもの |
|------|------|
| 脆弱性の修正 | CVE / GHSA の修正、セキュリティ上の修正 |
| 破壊的変更 | 互換性のない API・設定・動作の変更、対応環境（Node.js など）の要件変更 |
| 非推奨化 | 将来削除される API や設定 |
| 新機能 | 新しい API、オプション、コマンド、対応フォーマットなど |
| パフォーマンス改善 | 速度、メモリ使用量、バンドルサイズなどの改善 |
| バグ修正 | 上記以外の不具合修正 |

ドキュメントのみ、CI のみ、依存のみの更新、内部のリファクタリングは分類せず、件数だけ数える。

各項目は1行で書き、根拠になったリリースノートやコミット、アドバイザリへのリンクを付ける。項目が多いパッケージは、各分類で重要なものを5件程度に絞り、残りは件数とリンクで示す。

### F. 影響度を決める

PR 全体の影響度を、高、中、低の順に基準を当てはめて決める。最初に当てはまった影響度を採り、当てはまった基準を控える。

高は、次のどれかに当てはまる場合である。

- 破壊的変更か非推奨化（削除を含む）が D.3 の使用箇所に当たる
- D.5 で更新と関係ありとしたチェックが失敗している
- Renovate がロックファイルなどの更新に失敗している
- 更新後の版にも脆弱性が残る
- 対応環境の新しい要件をリポジトリが満たさない

中は、次のどれかに当てはまる場合である。

- 実行時に使われる依存の major 更新である
- 既定値や動作の変更が、プロダクトやツールの利用者に届く
- 破壊的変更はあるが、使用箇所は見つからない
- 変更内容を確認できなかったパッケージがある
- CI が実行中である
- D.5 で一時的とした失敗により、更新後の lint、テスト、ビルド、型検査が実行されていない

低は、高と中のどれにも当てはまらない場合である。新機能、パフォーマンス改善、バグ修正、脆弱性の修正だけの更新や、開発時だけ使われる依存の minor・patch 更新が当たる。

脆弱性の修正があることは、影響度を上げる理由にしない。修正の有無は別に示す。更新と関係のないチェックの失敗も、影響度を上げる理由にしない。失敗したことは「確認してほしい点」に別に示す。

D.5 で一時的とした失敗は、影響度を高にする理由にしない。再実行すれば解消する見込みであり、更新内容の問題ではないためである。更新後の検証が済んでいないことだけを中の理由とし、再実行が必要なことを「確認してほしい点」に書く。

### G. コメントの下書きを作る

`LANGUAGE` で書く。パッケージ名、版、API 名、ID は原文のまま書く。日本語の場合は、末尾の定型文を含めて全体を である調で書き、敬体と混ぜない。

次の形で書く。項目のない分類と節は見出しごと省く。1行目の目印は、手順2で調査済みかを判定するために使うので、必ず残す。`<HEAD_SHA>` には調査したときの `headRefOid` を入れる。

```markdown
<!-- renovate-pr-summary head=<HEAD_SHA> -->
## 依存更新の内容

影響度: 高 / 中 / 低（<当てはまった基準>）

| パッケージ | 更新 | 種別 | 影響するプロダクト・ツール | 脆弱性の修正 | 破壊的変更 |
|------|------|------|------|------|------|
| `<pkg>` | `<old>` → `<new>` | minor | Web サイト（実行時） | 1件 | なし |

CI: <成功 / 失敗 / 実行中>（<一時的な失敗や更新と関係のない失敗があれば、そのチェック名>）

### プロダクト・ツールへの影響

#### <プロダクト・ツール名>（実行時 / 開発時）
- 使用箇所に当たる変更: <変更内容>（`path/to/file:12`）
- 利用者から見える変化: <変更内容>（[v2.1.0](<link>)）
- CI: <関係するチェックの結果>

### `<pkg>` `<old>` → `<new>`

#### 脆弱性の修正
- [CVE-XXXX-XXXX](<link>)（High）: <概要>

#### 破壊的変更
- <変更内容>（[v2.0.0](<link>)）

#### 非推奨化
- ...

#### 新機能
- ...

#### パフォーマンス改善
- ...

#### バグ修正
- ...

<details><summary>分類しなかった変更: N件</summary>

ドキュメント、CI、内部リファクタリングなど。<比較リンク>

</details>

### 活用の提案
- <機能追加 / パフォーマンス改善 / リファクタ / 回避策の削除>: <何をするか>。根拠: <変更内容>（[v2.1.0](<link>)）。対象: `path/to/file:12`。大きさ: <小 / 中 / 大>

### 確認してほしい点
- <使用箇所に当たる破壊的変更や非推奨化>
- <失敗している CI（更新と関係のないものは、関係ないと判断した根拠も）>
- <一時的な失敗で再実行が必要なチェックと、そのために実行されていない lint・テスト・ビルド・型検査>
- <Renovate が更新できなかったロックファイル>
- <更新後の版にも残る脆弱性>
- <変更内容を確認できなかったパッケージ>

---
情報源: <リリースノート、CHANGELOG、OSV、GitHub Advisory などのリンク>
影響度は確認の手間の目安である。マージするかどうかは開発者が判断する。
```

「確認してほしい点」には事実だけを書く。「マージしてよい」「問題なし」といった判定や推奨は書かない。「活用の提案」は D.6 で提案とした項目だけを書き、提案がなければ節ごと省く。

### H. tanteki と yomiyasu でレビューする

`LANGUAGE` が日本語の場合は、下書きを出力先に書き出し、`Skill` ツールで `japanese-review` を呼んでレビューさせる。japanese-review には次を渡す。

- 依頼: 推敲
- 対象: 出力先の絶対パス
- 立場: 説明
- 文書の種類: PR コメント。検査の `--type` は `flow` とする
- 変えないこと: 1行目の目印、表、見出しの構成、影響度、パッケージ名・版・ID・ファイルパス・リンク
- 原資料: B〜D で集めた情報。原資料にない事実を加えない
- Git 操作と GitHub への投稿は行わない

`Skill` ツールが使えない場合と、`LANGUAGE` が日本語以外の場合は、このレビューを飛ばし、飛ばしたことを結果に書く。

### I. PR にコメントする

投稿の前に確認は取らない。既存のコメントの `id`（`COMMENT_ID`）を渡されていればそのコメントを書き換え、なければ新しく投稿する。

```bash
BODY_FILE=<出力先のパス>
if [ -n "$COMMENT_ID" ]; then
  gh api -X PATCH "repos/$REPO/issues/comments/$COMMENT_ID" -F body=@"$BODY_FILE" --jq .html_url
else
  gh pr comment "$PR" --repo "$REPO" --body-file "$BODY_FILE"
fi
```

コメントの URL を控える。投稿に失敗した場合は、エラーメッセージを控えて J に進む。

### J. 結果を返す

次を返す。

```
PR: #<番号> <タイトル>
head: <HEAD_SHA>
影響度: <高 / 中 / 低>（<当てはまった基準>）
影響するプロダクト・ツール: <名前（実行時 / 開発時）>, ...
脆弱性の修正: <件数>
更新後も残る脆弱性: <件数>
破壊的変更: <件数>（使用箇所に当たるもの: <件数>）
活用の提案: <件数>（<種類ごとの件数>）
CI: <成功 / 失敗 / 実行中>（<一時的な失敗があれば、そのチェック名と再実行が必要なこと>）
japanese-review: <済 / 飛ばした（理由）>（textlint: <合格 / 残った指摘>）
下書き: <出力先のパス>
コメント: <投稿 / 書き換え> <URL>（失敗した場合はエラーメッセージ）
```

## このスキルで扱わないこと

- PR のマージ、承認、変更要求、クローズ
- マージの可否の判定や推奨
- PR ブランチの checkout と、手元でのビルドやテストの実行
- 依存の更新そのものと、破壊的変更に合わせたコードの修正（手順4で見つけた差分の更新も含む）
- 活用の提案の実装
- Renovate の設定（`renovate.json`）の変更
