#!/usr/bin/env bash
# doc-chain-check.sh —— 文档链正主门禁（宪法第八节「落点自检/正主唯一」+「修订与批准有效性」的机械执法）
# 封堵目标：嵌套落点（changes/x/x/）、复制正主（副本承载状态）、副本伪批准（悬空 approved）
# 校验清单（唯一口径；跨平台兜底自编校验时不得增删项，fail-closed 语义不变）：
#   1. 嵌套检测：changes/ 下任意目录路径出现连续同名目录段（如 changes/x/x/）即失败
#      —— 仅查目录段；文件名含需求 ID（如 x-notes.md）不受限
#   2. 副本检测：同一需求 ID 的核心文档（prd*.md / spec.md / hld.md）出现在多个目录即失败
#      —— 含「活跃 + 归档」双位置并存（归档 = 移动非复制，残留即副本）
#   3. 悬空批准（仅活跃区；archive 为历史快照跳过）：spec/hld status ∈ {approved, implemented}
#      且同级存在 prd.md 时，prd.md status ≠ 已定稿即失败（免 PRD 的修复 Spec 无 prd.md，天然跳过）
#   4. 状态自洽（仅活跃区）：
#      a) hld status=approved 时「方案批准记录」表残留「待批准」行即失败；
#         status=draft 但批准表存在生效批准行（有效性列非待批准）即失败（旧批准冒充）
#      b) prd status=已定稿 且版本表表头含「四查」列时，版本表最后一个表格行须含「定稿」且含「通过」
#         （宪法第八节定稿前四查；旧格式表头无「四查」列不追溯，存量零影响）
#      c) prd 附D 区含 RESOLVED 的行须含「落点 =」（裁决落点，无落点不得标 RESOLVED；
#         中文「已解决」等旧式写法不触发）
#   5. 规范包同名唯一：ui-specs/ 按基础段（剥 -vN 后缀）分组，组内目录 >1 且未置「归档」者也 >1 即失败
#      —— 整体改版 -vN 版本包与旧包并存属生命周期合法形态（旧包 README 状态=归档）；无状态行按未归档计（fail-closed）
#   6. 上游未定稿预产（仅活跃区）：同级存在 spec.md / hld.md / tasks/*.md 而 prd.md status ≠ 已定稿即失败
#      —— 定稿门的机械执法：PRD 定稿只能由用户指令触发，定稿前产出下游工件属预产工件；无 prd.md 的免 PRD 修复天然跳过
# 用法：doc-chain-check.sh <项目根> [--diff <基准>]
#   --diff <基准>：仅校验基准以来 diff 涉及的需求目录（CI 批量模式）；无开关全量校验
# 存量违例处置：项目接入体检时对账清理，清零前本门禁保持拦截（fail-closed）
set -u

FAIL=0
detail=""

fail() { FAIL=1; detail="${detail}FAIL: $1
"; }

ROOT="${1:-}"
DIFF_BASE=""
[ "${2:-}" = "--diff" ] && DIFF_BASE="${3:-}"

if [ -z "$ROOT" ] || [ ! -d "$ROOT" ]; then
  echo "用法: $0 <项目根> [--diff <基准commit>]" >&2
  exit 2
fi
cd "$ROOT" || exit 2

# ── 校验 5：规范包同名唯一（不依赖 changes/——规范包落点为工作区根 ui-specs/，与 changes/ 平级，宪法第九节第 10 条）──
pkg_viol="$(for d in ui-specs/*/; do
  [ -d "$d" ] || continue
  n="$(basename "$d")"
  base="$(printf '%s' "$n" | sed -E 's/-v[0-9]+$//')"
  st="$(grep -oE '状态(：|:)[[:space:]]*(draft|可用|归档)' "${d}README.md" 2>/dev/null | head -1 | grep -oE '(draft|可用|归档)$' || true)"
  printf '%s|%s\n' "$base" "$st"
done | awk -F'|' '
{
  cnt[$1]++
  if ($2 != "归档") live[$1]++
}
END {
  for (k in cnt) if (cnt[k] > 1 && live[k] > 1)
    printf "基础段 %s：%d 个目录中 %d 个未置「归档」（同真源同业务大项禁新建；整体改版 -vN 版本包并存时旧包 README 状态须=归档）\n", k, cnt[k], live[k]
}')"
[ -n "$pkg_viol" ] && fail "ui-specs/ 同一基础段多个未归档规范包（正主唯一，落点自检见 ui-spec-guide 生成管线步 4）:
$pkg_viol"

if [ ! -d "changes" ]; then
  if [ "$FAIL" -eq 1 ]; then printf '%s' "$detail"; echo "DOC-CHAIN FAIL"; exit 1; fi
  echo "DOC-CHAIN PASS（无 changes/ 目录，文档链无对象；规范包校验完成）"
  exit 0
fi

# ── 校验 1：嵌套同名目录段（含 archive——结构非法永久非法）──
nested="$(find changes -type d | awk -F/ '{for(i=2;i<NF;i++) if($i==$(i+1)){print;break}}')"
[ -n "$nested" ] && fail "嵌套同名目录段（合法路径禁止连续同名目录段）:
$nested"

# ── 校验 2：副本检测（核心文档按 需求ID/文件名 对账，重复即副本）──
dupes="$(find changes \( -name 'prd*.md' -o -name 'spec.md' -o -name 'hld.md' \) -type f | awk -F/ '
{
  id=$2; f=$NF
  if(id=="archive"){ id=$3; sub(/^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-/,"",id) }
  key=id"/"f
  if(!(key in cnt)){ cnt[key]=0; paths[key]="" }
  cnt[key]++
  paths[key]=paths[key]"\n  "$0
}
END { for(k in cnt) if(cnt[k]>1) printf "副本 %s x%d:%s\n", k, cnt[k], paths[k] }')"
[ -n "$dupes" ] && fail "同一需求 ID 的核心文档出现多份（正主唯一，副本承载的状态/批准无效）:$dupes"

# ── 校验 3+4：状态校验（仅活跃区；archive 历史快照跳过；--diff 时仅限涉及的需求）──
get_status() { sed -n '1,15p' "$1" 2>/dev/null | sed -n 's/^status:[[:space:]]*//p' | head -1; }

diff_ids=""
if [ -n "$DIFF_BASE" ]; then
  diff_ids="$(git diff --name-only "$DIFF_BASE" -- changes/ 2>/dev/null | sed -n 's|^changes/\([^/]*\)/.*|\1|p' | sort -u)"
fi

for req_dir in changes/*/; do
  [ -d "$req_dir" ] || continue
  id="$(basename "$req_dir")"
  [ "$id" = "archive" ] && continue
  if [ -n "$diff_ids" ] && ! printf '%s\n' "$diff_ids" | grep -qx "$id"; then
    continue
  fi

  prd="${req_dir}prd.md"; spec="${req_dir}spec.md"; hld="${req_dir}hld.md"
  prd_status=""
  [ -f "$prd" ] && prd_status="$(get_status "$prd")"

  # 3. 悬空批准：spec/hld 已批但正主 PRD 未定稿
  for doc in "$spec" "$hld"; do
    [ -f "$doc" ] || continue
    st="$(get_status "$doc")"
    if [ "$st" = "approved" ] || [ "$st" = "implemented" ]; then
      if [ -f "$prd" ] && [ "$prd_status" != "已定稿" ]; then
        fail "悬空批准: ${doc#changes/} status=$st 但正主 prd.md status=${prd_status:-（无）}（副本/未定稿来源的批准无效）"
      fi
    fi
  done

  # 4a. hld 批准表自洽
  if [ -f "$hld" ]; then
    hst="$(get_status "$hld")"
    if [ "$hst" = "approved" ]; then
      if sed -n '/^## 方案批准记录/,/^## /p' "$hld" | grep -q '待批准'; then
        fail "状态不自洽: ${hld#changes/} status=approved 但方案批准记录残留「待批准」行"
      fi
    elif [ "$hst" = "draft" ]; then
      if sed -n '/^## 方案批准记录/,/^## /p' "$hld" | grep -qE '\|[[:space:]]*有效([^性]|$)'; then
        fail "状态不自洽: ${hld#changes/} status=draft 但批准表存在生效批准行（旧批准冒充，批准失效应清表）"
      fi
    fi
  fi

  # 4b. prd 定稿与版本表一致 + 定稿前四查（表头含「四查」列才启用——旧格式存量不追溯）
  if [ -f "$prd" ] && [ "$prd_status" = "已定稿" ]; then
    if grep -q '^## 版本' "$prd"; then
      # 版本表节 = 「## 版本」行起，至下一个非「版本」打头的 ## 节标题（附D 等后续表格行不混入）
      ver_sec="$(sed -n '/^## 版本/,/^## [^版]/p' "$prd")"
      last_row="$(printf '%s\n' "$ver_sec" | grep '^|' | tail -1)"
      header_row="$(printf '%s\n' "$ver_sec" | grep '^|' | head -1)"
      case "$last_row" in
        *定稿*) : ;;
        "") fail "状态不自洽: ${prd#changes/} status=已定稿 但版本表无表格行" ;;
        *) fail "状态不自洽: ${prd#changes/} status=已定稿 但版本表最新行无「定稿」" ;;
      esac
      case "$header_row" in
        *四查*)
          case "$last_row" in
            *通过*) : ;;
            *) fail "四查未通过: ${prd#changes/} 已定稿但版本表最新行「四查」列 ≠ 通过（宪法第八节定稿前四查；增删 REQ 修订后须重跑再请定稿）" ;;
          esac ;;
      esac
    fi
  fi
  # 4c. 附D RESOLVED 落点（裁决落点——决策与需求面断链防线；中文旧式写法不触发）
  if [ -f "$prd" ] && grep -q '^## *附D\|^## 附D' "$prd" 2>/dev/null; then
    res_row="$(sed -n '/^## *附D/,/^## /p' "$prd" | grep 'RESOLVED' | grep -v '落点 *=' || true)"
    [ -n "$res_row" ] && fail "裁决断链: ${prd#changes/} 附D 存在无落点的 RESOLVED 行（宪法第八节：无落点不得标 RESOLVED，落点 = REQ/O/非目标/A/C）: $(echo "$res_row" | head -1 | cut -c1-80)"
  fi

  # 6. 上游未定稿预产：同级已有 spec/hld/tasks 而正主 prd.md 未定稿（定稿门执法；无 prd.md 的免 PRD 修复跳过）
  downstream=""
  [ -f "$spec" ] && downstream="spec.md"
  [ -f "$hld" ] && downstream="${downstream:+$downstream }hld.md"
  if [ -d "${req_dir}tasks" ] && [ -n "$(find "${req_dir}tasks" -maxdepth 1 -name '*.md' -type f 2>/dev/null | head -1)" ]; then
    downstream="${downstream:+$downstream }tasks/"
  fi
  if [ -n "$downstream" ] && [ -f "$prd" ] && [ "$prd_status" != "已定稿" ]; then
    fail "上游未定稿: ${req_dir#changes/} 存在下游工件（${downstream}）但正主 prd.md status=${prd_status:-（无）}（定稿只能由用户指令触发；定稿前产出属预产工件，停回定稿门）"
  fi
done

if [ "$FAIL" -eq 1 ]; then
  printf '%s' "$detail"
  echo "DOC-CHAIN FAIL"
  exit 1
fi
echo "DOC-CHAIN PASS（嵌套/副本/悬空批准/状态自洽/四查/裁决落点/上游定稿/规范包同名唯一 全绿）"
exit 0
