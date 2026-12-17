# 项目接入体检清单（Onboarding Checklist）

> 用途：新项目 / 新接手项目开工前 30 分钟的接入体检（九步 SOP 的前置，非场景编码任务）。体检产出《接入行动清单》，**P0 项完成前不进入任何 AI 编码任务**。

## 体检表

### A. L2 规则层（最优先）
| 检查项 | 判据 |
|---|---|
| 根级 AGENTS.md 存在？ | 无 → 用 assets/AGENTS.md.template 从零建（P0） |
| 内容质量？ | 六区块齐（身份/技术栈版本锁定/命令速查/R 规则/风险区/出错去哪查）？风险区清单带 risk-zones-begin/end 机器标记？规则有 R 编号 + 违反后果？行数 ≤150 上限（规则越少越好，够用即止）？ |
| 双源风险？ | AGENTS.md 与 CLAUDE.md/.cursorrules 并存 → 收敛为单一事实源 + 单行指针（P0） |
| 模块级规则？ | 高风险模块（支付/鉴权）有无模块级 AGENTS.md？框架全局行为（ORM 租户过滤等）在**根级**（作用域定层级，不跟内容主题）？ |
| 领域规则库摘入？ | 新项目 Java/Python 后端模块 → references/java-backend-discipline.md / python-backend-discipline.md 全量落为**该模块 AGENTS.md** 的 R 规则主体（P1）；已有项目 → 仅核对既有 AGENTS.md 是否已覆盖同域规则，缺口记入行动清单待落地，不跳过确认直接改 |
| 内部框架盲区？ | 依赖内部 jar（训练数据没有 + 源码不在）→ 框架关键行为写进规则常驻；长尾提名 L4（人控去向，项目内不落盘） |

### B. 门禁层
| 检查项 | 判据 |
|---|---|
| CI 存在？ | 无 → 至少先建：lint + 类型 + 单测三件套（P0） |
| 架构执法？ | 无 import-linter/ArchUnit/依赖规则 → 按 contract-toolbox 补（P1） |
| 越界检测？ | 无 → 装 assets/boundary-check.sh（P1） |
| 风险区门禁？ | 风险区清单非空而无门禁 → 装 assets/risk-zone-check.sh + `[risk-ok: @<批准人>]` 约定（P1）——清单非空而门禁缺失 = AI 可擅改风险区 |
| 测试对应性检查？ | 改行为代码必须给出 AC↔测试对应——装 assets/ac-coverage-check.sh（P1，开箱）：卡声明 ## 测试文件清单 + spec_ac 校验（taskcard-template 定义格式）；断言语义对应仍归人审三焦点 |
| 断言强度门禁？ | 项目将产出 risk: high 卡 → AGENTS.md 登记 mutation-engine 块（格式见 assets/AGENTS.md.template / mutation-gate.sh）+ CI 装 assets/mutation-gate.sh（P1）；暂无引擎可先写 engine: 无（理由）显式豁免攒基线，后补登记启用拦截——高危卡在场而缺登记块 CI 即失败（fail-closed）；纯资产（md/图片等交付工件）不计入行为文件、不触发（需求工件仓与实现仓分离时，三判据在实现仓 diff 上生效） |
| 集成测试环境？ | risk: high 卡需真依赖验证 → CI runner 有 docker/testcontainers 可用？AGENTS.md 登记 integration-mark 块（assets/AGENTS.md.template）→ ac-coverage-check --integration-mark 启用执法；未登记 = 该判据不生效（缺口显式留痕，不假装有）——本地跑不了集成测试时验收证据显式登记"未在本地执行，待 CI" |
| 测试地图与 E2E/契约执法？（jjtest 存在检测） | 项目仓 `quality/test-map.md` 在场且过 `test-map-check.sh`（jjtest 物料）？E2E 冒烟脚本/运行时契约校验能力可用？——只做存在检测，地图内容与工程判据归 jjtest（未安装 jjtest = 本项判据不生效，缺口显式留痕；发布门 E2E 证据行格式仍按 gates.md 发布证据包节独立使用） |
| UI 执法脚本落位？（适用 UI 规范管线项目） | 使用 jjspec UI 规范管线的项目，门禁脚本**必须落项目副本**（技能库是本机私有仓库，CI/协作者环境拿不到）：`page-excerpt-check.sh`、`task-done-gate.sh`、`pixel-diff.mjs`、`ui-pack-check.sh`、`menu-recon-check.sh` 拷入项目 `tools/ci/`，**副本头部登记来源版本戳**（拷自技能库 commit 短 hash，技能库升级后重拷防双源漂移），CI 挂载 `--diff` 批量模式（在场卡对账打回）；`tools/ci/**` 属项目风险区的，拷贝动作 AI 执行、commit 按该项目 AGENTS.md 走 `[risk-ok: @<批准人>]`。已接入项目在下次体检时补落——缺副本 = 视觉验收/摘录对账仅靠 AI 自觉跑单卡模式，机械闭环破口 |
| 反馈速度？ | 单测能否秒级/分钟级跑完？不能 → AL2 模式暂不可用，先补 |

### C. 文档层（L3）
| 检查项 | 判据 |
|---|---|
| PRD/Spec？ | 需求是否只存在于对话/脑中 |
| HLD？ | 有无架构文档与风险节 |
| ADR 目录？ | docs/adr/ 存在？刻意设计有无留痕？ |

### D. 代码架构层
| 检查项 | 判据 |
|---|---|
| 反模式扫描 | 按 antipatterns.md 八项打勾（上帝类：Top 文件行数；utils：数量与职责；静态可变状态；循环依赖） |
| 测试覆盖比 | 测试文件数 / 源文件数——**快速粗筛信号**（文件数 ≠ 断言覆盖）：<10% 触发深入检查，实际跑测试看通过数与断言质量；目标模块级先达 40%+ |
| 变更聚簇 | Git 历史抽查：功能 commit 平均跨几个顶层模块（≥3 = 边界切错嫌疑） |

### E. 回流层
| 检查项 | 判据 |
|---|---|
| 知识回流机制 | AI 出错有无归因回流的固定动作？（无 → 按 skill 的 references/feedback-loop.md 机制执行：当场散写 L1~L3，L4 人控；**项目内禁止创建** feedback-loop.md 等机制/台账文档） |

### F. 安全部（AI 协作特有红线）
| 检查项 | 判据 |
|---|---|
| 密钥扫描进 CI？ | 无 gitleaks/trufflehog 之类扫描 → 补（P1，**直接用 `assets/ci-snippets/github-actions-gitleaks.yml`，勿自行编写**——permissions/fetch-depth 有坑）——AI 硬编码密钥、生成"格式像密钥的字符串"人眼难辨，必须机器扫 |
| 人审强制链？ | 见下方《人审强制链四条》——仅配 CODEOWNERS ≠ 强制（P1）：文件只负责"谁审"，"不审不能合"由分支保护/审批规则提供 |
| 数据分级×模型位置矩阵？ | 未定义"哪些数据允许进哪类模型（本地/私有化/公有云）" → 架构师定矩阵写进 AGENTS.md（P1，**人的决策项非 AI 自查项**）——没有矩阵时，每次请求都在隐性做合规决策 |

### 《人审强制链四条》（平台无关，接入时逐条落实并验证）

人审是稀缺资源：全仓必审 = 人审通胀 = 橡皮图章。人审只加在**少数关键位置**，且必须真的拦得住。三条清单由人划定（决策项），不是 AI 自查项：

| 必审范围（三类，缺一即漏） | 内容 |
|---|---|
| ① 风险区代码路径 | AGENTS.md 第 5 节风险区清单的 glob——**与清单同源同步，禁止另编一份（双源必漂移）** |
| ② 门禁资产自身 | AGENTS.md、门禁脚本、CI 工作流、CODEOWNERS 本身——改它们等于改门禁（清单可被自我缩小的攻击面） |
| ③ 依赖与锁文件 | package.json / pom.xml / pyproject.toml **及锁文件**（锁文件才是实际生效版本）——防 Agent 顺手装包 |

| 四条要求 | 判据 |
|---|---|
| ① 谁审已指定 | 三类路径已进 CODEOWNERS（或平台等价物），owner 是真正的领域负责人，不是全员/别名凑数 |
| ② 不审不能合 | 目标分支已开"Code Owner 审批必需"的分支保护/审批规则；**且作者自批已禁止**（平台默认允许自批时必须显式关闭——否则 Agent 自提自批即通关） |
| ③ 接入即验证 | 用**无批准的测试 PR**触碰风险区路径，确认平台真的拦截——配了没生效 = 没配 |
| ④ 平台无强制能力时的兜底（**诚实口径：脚本不是防线**） | 平台不能强制审批（如 GitLab Free：CODEOWNERS 仅作建议评审人、不阻止合入）→ 三层兜底，**做不到哪层就在 AGENTS.md 显式记录该缺口**：① **目标分支禁直推**（强制走 MR/PR，至少留下评审痕迹——唯一不依赖平台套餐的手段）；② 启用 CI 门禁脚本 risk-zone-check.sh——它检查**标记格式、非占位符及不同名**，**不能证明批准属实或禁止平台账号自批**（名字可伪造，账号可能有别名）；③ 在 AGENTS.md 第 5 节写明缺口声明（见下表） |

**缺口声明模板**（平台无强制能力时必须写进 AGENTS.md，否则后来者会误以为门禁=已批准）：

```markdown
> ⚠️ 本项目托管平台无法强制 Code Owner 审批（原因：<如 GitLab Free / 未购买企业版>）。
> `[risk-ok: @某人]` 标记**不证明**批准属实——脚本只核验标记格式、非占位符及与作者不同名，不等同平台账号身份校验。
> 风险区改动合入前，审者必须人工核验批准事实（找标记上的人确认，或查 MR 评审记录）。
```

### 附：CODEOWNERS 平台对照表（**不下发统一模板文件——语法不通**）

| 平台 | 文件位置（查找顺序） | 语法 | "不审不能合"的开关 | 强制能力可用性 |
|---|---|---|---|---|
| GitHub | `.github/`、根目录、`docs/` | .gitignore 风格 glob | 分支保护 / Ruleset 勾 "Require review from Code Owners" | ✅ |
| GitLab | 根目录 → `docs/` → `.gitlab/`（只认第一个） | .gitignore 风格 glob | 受保护分支 + "Require approval from code owners" | ❌ **Premium 起**；Free 仅为建议评审人 |
| Gitea | `./` → `docs/` → `.gitea/` | **Go 正则**（支持 `!` 取反） | 分支保护勾 "Require review from code owners" | ✅ 但**默认允许作者自批自 PR**，须把 required approvals ≥2 或启用 BlockAdminMergeOverride |
| Gitee（企业版） | 根目录 / `.gitee/` / `docs/` | 支持正则 | 保护分支 + 评审人设置 | 企业版功能 |

> 迁移提醒：GitHub/GitLab 的 glob 写法搬到 Gitea/码云会被当正则解析，匹配结果完全不同——按目标平台语法重写，不要复制。

## 行动清单模板

```markdown
## 《<项目名> 接入行动清单》YYYY-MM-DD
| 优先级 | 行动 | 产物 |
|---|---|---|
| P0 | 建根级 AGENTS.md（六区块，R 编号） | AGENTS.md |
| P0 | CLAUDE.md 收敛为单行指针 | CLAUDE.md = 1 行 |
| P1 | CI 补越界检测（extract-boundary + boundary-check）+ 测试对应性门禁（ac-coverage-check）+ done 语义对账（task-done-gate，红线条目含对账点格式兜底） | ci.yml 修订 + .github/scripts/ |
| P1 | CI 补密钥扫描 + 数据分级矩阵 | ci.yml + AGENTS.md |
| P1 | 人审强制链：三类必审路径进 CODEOWNERS + 开分支保护（禁直推 + 禁自批）+ 测试 PR 验证拦截 | CODEOWNERS + 分支保护配置 |
| P1 | 平台无强制能力时：AGENTS.md 写缺口声明（标记不证明批准） | AGENTS.md 第 5 节 |
| P1 | 风险区门禁进 CI（risk-zone-check.sh + [risk-ok: @批准人] 约定） | ci.yml 增补 |
| P1 | 高风险模块补模块级 AGENTS.md | modules/payment/AGENTS.md |
| P2 | import-linter 契约 ×3 | pyproject 增补 |
```
