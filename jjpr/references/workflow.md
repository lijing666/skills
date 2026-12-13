# jjpr 标准工作流（十步详解）

本文是 SKILL.md"标准流程"的逐步展开。前提：人工已建好特性分支或
worktree，代理在其上工作；所有 GitHub 操作经 `jjpr` 以 App 身份执行。
对用户呈现的唯一动作是 `jjpr --title …`（推送 + 建 PR）；文中其余
jjpr 形态（doctor / push / gh）为内部编排命令。
Windows 原生环境下 `jjpr` 指 `jjpr.ps1`（调用形式见 SKILL.md 平台支持节），
步骤与本文一致。

## 1. 预检身份链路

开工时在项目仓库内执行一次：

```bash
jjpr doctor
```

逐项检查 curl / openssl / gh / 配置 / 私钥 / origin 仓库 / 令牌生成 /
gh 访问，任一失败即停（fail-fast）并给出修复指引。预检不过，不进入
后续步骤——尤其不要退回个人凭据"先干着"。

## 2. 理解任务（从 Issue 或需求描述）

```bash
jjpr gh issue view <编号>
jjpr gh issue view <编号> --comments
```

提取：期望行为、验收标准、复现步骤、约束、相关标签与里程碑、已有
讨论、关联 PR/Issue。任务含糊时，先提出聚焦的问题再动手；不擅自
扩大范围。

## 3. 检查仓库现状

动手前确认环境与约定：

```bash
git status --short        # 工作区干净再开工
git branch --show-current # 确认在人工建好的特性分支上（不是 main）
git remote -v
jjpr gh repo view
```

阅读仓库的贡献说明、agent 说明、CI 配置、构建配置与相关架构规则。
优先用仓库自带的命令，不发明新命令。

## 4. 实现变更

做满足任务的最小连贯变更：

- 保持既有架构与约定，不改无关文件。
- 发现必须做的后续事项超出范围时，写进 PR 说明，不静默扩权。
- 本地小步提交，每步可独立回滚；**AI 执行的 commit 统一署执行者（bot）名，禁止借用户名义署名**（与安全红线 6「操作可归因到 App bot 身份」同一原则延伸到本地 commit；触碰风险区时的 `[risk-ok: @<批准人>]`：用户明确发出 jjpr 指令即视为用户本人批准——jjpr 以 App 身份执行、commit author 为 bot，批准人填用户本人 GitHub 账号与署名纪律无冲突（bot ≠ 批准人，同名检查恒过）；**账号一律本地机械解析 `gh api user --jq .login`（gh 经 doctor 预检必在），禁止向用户索要账号数据**；仅用户指明批准人为第三人、解析失败或多账号歧义时才询问账号（`git config` 全局身份为中文名/邮箱，不可作为账号来源；批准人不得填 AI/bot）。风险区判据与清单以项目根 AGENTS.md `risk-zones-begin/end` 块为唯一正源，标记语义与脚本检查机制见 jjspec AGENTS.md.template / principles-v1.md，不在此复制）：

```bash
git -c user.name='jj-ai-agent' \
    -c user.email='5173699+jj-ai-agent[bot]@users.noreply.github.com' \
    commit -m "..."
```

- 用 `-c` 而非 `--author`：`-c` 连 committer 一起改（author 与 committer 一致），`--author` 只改 author，GitHub 会显示 "bot authored, 个人 committed" 双人署名易混淆。
- 邮箱必须用 jj-ai-agent 账号的真实 noreply（`<AppID>+jj-ai-agent[bot]@users.noreply.github.com` 形态，ID 以 GitHub App 设置页核实为准），禁止占位——占位 noreply 会被 GitHub 按用户名解析到同名真人账号（2026-11 事故，5 条提交归属陌生人）。
- 代码注释里的 author 字段不受此条约束，仍按项目约定填写人名。
- **提交信息格式**：conventional commit `<type>(<scope>): <subject>`，scope 可选（全局性变更省略）；type 枚举、subject 约定与按卡 commit 示例以项目宪法 AGENTS.md **R-GIT** 为正源，不在此复制——PR 内每个 commit 同样守此格式。

## 5. 跑确定性检查

至少跑仓库适用的：格式化、静态检查、类型检查、单元/集成测试、构建；
若仓库配置了架构/依赖边界检查（如 dependency-cruiser、ESLint 边界、
import-linter、ArchUnit），一并执行。没跑过的不说通过。

## 6. 提交（本地）

提交前自查：

```bash
git status
git diff --check
git diff
```

绝不提交：密钥、私钥、含凭据的 .env、仓库未明确要求的生成产物。

## 7. 推送（App 身份）

```bash
jjpr push
```

内部行为：生成安装令牌 -> 清空继承的凭据助手（钥匙串等个人凭据被
隔离）-> 注入 jjpr 专用凭据助手 -> 以 HTTPS 推送当前分支。origin 是
SSH 形式也能推（不改 remote 配置）。需要附加 git 参数时透传，
如 `jjpr push --force-with-lease`（受保护分支除外）。

## 8. 创建 PR（App 身份）

```bash
jjpr --base <默认分支> --title "<简洁标题>" --body-file <正文文件>
```

`jjpr` 默认动作会先推送再创建；也可拆开用 `jjpr push` +
`jjpr gh pr create`（内部命令）。
PR 正文应包含：

- 摘要：改了什么、为什么
- 已跑的检查及结果
- 已知局限
- Issue 引用（如 `Closes #123`）

不声称已获人工批准。

## 9. 监控 CI 与响应评审

```bash
jjpr gh pr checks <PR号>
jjpr gh pr view <PR号>
```

- CI 失败且因本变更：诊断、修复、重推、汇报改了什么。
- **重触发（retrigger）与内容提交分离**——重新点燃 CI 按序选路，所选路径与失败原因须向用户播报（重试权不在手时禁止自行换路）：
  1. `jjpr gh run rerun <run-id>`——被拒（如 "workflow file may be broken"）即记录原因转下一条，不反复重试；
  2. `jjpr gh workflow run <workflow> --ref <分支>`——注意 if 条件过滤：触发条件限定 `push`/`pull_request` 的 job 在 `workflow_dispatch` 上下文会被整体跳过，不适用即换下一条；
  3. 空提交扳机：`git commit --allow-empty -m "ci: retrigger <原因>"` + `jjpr push`。
  扳机一律空提交；卡片/PRD/状态等文档增量按阶段收口攒批提交，禁止卷进重跑提交（反例：一次交付因逐轮重跑拆出 4 个 docs 碎提交，且末次续接区更新漏在工作区未提交）。
- **推送输出即事实**——本应 fast-forward 的推送出现 `[new branch]` 等异常即停，`git ls-remote` 对账远端 sha；head 分支可能已被「PR 合并 + 删源分支」改变状态，推送前先核对 PR 状态可避免误建孤儿分支。
- 评审意见可执行：落实后重跑相关检查再重推。
- 每次重推后，视为此前的人工批准可能需要刷新（部分仓库要求批准
  最新提交）。

## 10. 合并边界

不绕过分支保护、ruleset、CODEOWNERS、必需人审。仓库要求 Code Owner
批准时，PR 就绪后明确输出：

```text
PR ready for human approval.
```

并停止。除非仓库政策明确允许 AI 自动合并且检查/批准全部满足，否则
合并由人决定。管理员旁路、强推受保护分支、换个人凭据绕门，一律禁止。
