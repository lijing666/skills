---
name: jjui
description: "管理后台前端 skill：基于 React+Ant Design 或 Vue3+Element Plus。原型模式（工作流 A/B/C）生成可运行、可冻结、可直接接入 jjspec HTML 原型路线的后台原型工程；真实产品模式（工作流 D）在栈匹配的产品侧前端工程中编写管理后台页面与增量修改。适用于客户/订单/运营/配置类后台、列表-详情-表单-设置页面，以及需要用真实组件库替代手绘页面、并把原型交付给 jjspec 做后续 UI 规范与实现验收的场景；不适用于营销页、小程序、移动端、图片像素级还原或生产级架构设计。"
metadata:
  version: 0.2.44
  created: "2026-11-08"
---

# jjui · 管理后台前端生成

以真实组件库为视觉真源，以组合层（壳层 + Token + 组件 + 排布配方）约束视觉一致性；原型模式（工作流 A/B/C）另以页面计划管需求覆盖、以确定性检查管工程与渲染层质量、以 jjspec-ready 桥接层承接后续 UI 规范管线。

## 组合层（Admin UI Composition Layer）

界面质量不靠堆模板，靠四层约束：

- **壳层**：`src/layouts/AdminLayout` 提供顶栏/侧栏/内容区框架，分隔线与间距单源在 `src/styles/admin.css` 壳层段落；布局文件不内联分隔线样式，页面标题距顶栏不得过远。
- **Token**：`src/styles/tokens.css` 统一色彩、间距、圆角、阴影；页面样式不得绕过 Token。
- **组件**：`src/components/jui/` 下七个受控组合组件——`JuiPageHeader`、`JuiSectionCard`、`JuiMetricCard`、`JuiToolbar`、`JuiStatusTag`、`JuiEmptyState`、`JuiMasterDetail`；页面必须声明并实际使用计划内组件。
- **配方**：每页在 page-plan 的 `composition.recipe` 中登记排布配方（`dashboard` / `list` / `detail` / `form` / `settings` / `workspace` / `canvas` / `ide`），机械校验拒绝配方外排布与"声明未使用"组件。
- **文案语言**（本条为文案语言正源，`composition-layer.md` 不复述）：全部用户可见文案（标题、描述、label、按钮、提示、说明、空态）一律中文，原型与真实产品工程（工作流 D）同判据。判据只问一句：**这串字符将来要不要翻译？** 要翻译的必须已是中文；机器标识符不受限（枚举值、事件名、状态机标识、样例标识如 `SCHEMA_PUBLISHED`、`batch`、`qwen3-4b-local` 是代码常量，不是文案）。文档内部编号（`R15`、`ADR-0003`）与裸错误码（`409 DATA_STALE`）不是机器标识符——它们指向文档或代码世界，用户看不懂，禁止进入可见文案；面向用户的提示只写现象、原因与下一步动作。

判定与排布细节见 `references/composition-layer.md`。

## 适用边界

- 管理后台前端，默认桌面端：原型工程（工作流 A/B/C）或产品侧真实前端工程（工作流 D）。
- 只支持 React + Ant Design 或 Vue3 + Element Plus（原型与真实工程同判据）。
- 工作流 A/B/C：所有数据固定 Mock；不接真实后端、数据库、鉴权或生产 API。
- 工作流 D：真实工程页面编写——不初始化工程、不建 `.jjui/` 契约；数据层暂无真实 API 判据（loading/error/空态三态、鉴权、错误码处理），按项目既有约定实现。
- 不做营销页、小程序、移动端、图片像素级还原、UI 规格生成或生产级架构。
- 首次创建原型（工作流 A）必须显式选择技术栈；写入 manifest 后锁定，不在原项目内切换栈。

## 工作流 A：新建后台原型

1. **范围判定**：确认是管理后台前端原型；非后台需求拒绝本技能。
2. **技术栈确认**：显式选择 `react-antd` 或 `vue3-element-plus`；未选择时停靠询问。
3. **页面计划封闭**：读取 `references/page-archetypes.md`，列出页面、路由、菜单、字段、操作、状态、Mock 数据和假设；含表格的页面按「有无新增类入口」归类业务记录/免分页白名单（判据见 `composition-layer.md` 表格段），归类歧义处批量停靠交用户确认。操作文案按命名判据（`page-archetypes.md` 操作与状态段）在登记时定稿——登记即定稿，实现不得改名。
4. **初始化工程**：运行 `scripts/init_prototype.py` 从对应模板复制工程；先读 `references/prototype-contract.md`。
5. **实现页面**：先读 `references/page-splitting.md` 做页面内四层归属判定（Page / Feature / Service / Shared），Service 契约落 `src/services/`，封闭交互单元落 `features/`；再按栈读 `references/react-antd.md` 或 `references/vue3-element-plus.md`；按页面计划的 `composition.recipe` 用组合层组件排布，以组件库组件填充内容。
6. **锚点与分层**：给页面、区域、操作、动态区加稳定 `data-jjui-*` 锚点；静态结构文案入页面计划，动态数据放显式 `data-jjui-data` 区。
7. **机械校验**：运行 `scripts/check_prototype.py <原型目录>`；修复到 PASS。
8. **实跑验证**：按 manifest 启动工程，逐页实跑，确认无控制台错误、页面不空白、声明交互可演示；截图按 `references/prototype-contract.md` 截图物证纪律段落盘，每张落盘后立即核验存在且非 0 字节；交付前用 `scripts/evidence.py check` 逐页对账（命名 + 非 0 字节）。交互演示一律用 playwright 原生 click/fill 等真实输入事件，禁止 JS `el.click()` 注入点击——antd 等组件的事件可能不响应注入点击，会误判交互失效。**升级依赖后必须重启 dev server 再验证**（旧进程的 `.vite/deps` 预构建残留会静默供给旧版组件，让新 API"看起来未实装"；必要时删 `node_modules/.vite`）。行为级必演示条目（逐条浏览器实跑确认，机械校验不覆盖，未演示 = 未验证）：①每个登记的表单提交操作必演示一次非法提交（空必填或非法格式），确认错误**就地展示**在字段下方而非弹 `message` 提示框拦截（判据正源：`composition-layer.md` 表单段校验条）；②新增行/新增项类操作演示后，确认新项处于**可编辑态**（字段控件可输入修改），不是只读展示行。工作流 B/C 的"实跑验证"即指含本条目清单的验证。
9. **交付**：输出启动命令、页面清单、已实现交互、Mock 假设和未验证项，以及"规范坑回流清单"——执行过程中发现的与技能判据冲突的组件库事实（版本差异、API 不存在、静默失败）；不宣称业务需求或生产验收通过。
   - 回流纪律：每条回流必须给出可定位源（文件 + 行号 + 原文引用），引用不出原文的判断一律不提出；版本口径以模板 `package.json` 为准，引用他版资料先声明版本差异。
   - 新鲜度纪律：重载技能或跨会话续作时，先重读本次工作涉及的判据正源（`references/*.md`）再下结论，不得拿缓存 grep 结果或记忆当现状；判据是否漂移以 `manifest.jjui_version` 与 SKILL.md 声明的技能版本对账为准（不一致时 `check_prototype.py` 必报）。

## 工作流 B：需求增量修改

触发：任何对既有原型工程（含 `.jjui/` 目录的工程）的改动请求，无论多小——改样式、改文案、加按钮都算；不得绕过本工作流直接改代码。

1. 先改 `.jjui/page-plan.json`，登记新增/修改/删除页面、字段、操作、状态和 `composition` 契约；操作文案按命名判据在登记时定稿（判据正源：`references/page-archetypes.md` 操作与状态段）。
2. **修改前分析**：读入口文件与已登记 `features/`，判定改动归属——归属既有 Feature 只改该文件；新职责新建 Feature 并登记 `features`；禁止直接向入口文件追加油浮层、Tab pane、伴随面板实现体（判据正源: `references/page-splitting.md` 修改前分析段）。
3. 只修改受影响页面及必要共享模块；不重写 `src/custom/`。
4. 不切换技术栈、不重排页面 ID。
5. 重跑 `check_prototype.py` 与受影响页面的实跑验证；check FAIL 时不得交付，修复到 PASS 为止。
6. 交付增量对账清单，标明未受影响页面；如过程中发现与技能判据冲突的组件库事实，一并输出"规范坑回流清单"。

## 工作流 C：规范对齐巡检

存量工程按当前判据全面自查与修复，适用于判据更新后清理旧工程、或交付前全面验收：

1. **逐页实跑截图**：按 manifest 启动工程，按 `references/prototype-contract.md` 截图物证纪律段逐页落图。
2. **对照判据检查**：以 `references/composition-layer.md` 全部判据为清单逐条对照；壳层与全局组件问题（布局壳、菜单、指标卡等）单列在前。
3. **输出违规清单**：每条 = 页面 + 判据名 + 证据（截图路径；场景图按需临时导出到工程外）+ 修复建议；经确认后再动手修复。
4. **修复与回归**：修复后重跑 `check_prototype.py` 与 `evidence.py check`，同名覆盖重拍受影响页截图；本工作流只引用判据正源，不复述判据内容。

## 工作流 D：真实产品页面编写

触发：对产品侧真实前端工程（无 `.jjui/` 目录的原型工程之外的产品工程）的管理后台页面编写或增量修改请求，且工程满足栈匹配（见第 1 步）。原型工程的改动一律走工作流 A/B/C，不得用本工作流。

1. **栈匹配检测**：读工程 `package.json`——react 工程须依赖 `antd`，vue 工程须依赖 `element-plus`；刚好匹配双栈之一才可用本工作流，不匹配即停靠说明本技能只支持双栈，退出。
2. **首次接入**：工程未引入组合层时，从对应栈模板复制 `src/components/jui/`（七组件）与 `src/styles/tokens.css`、`src/styles/admin.css` 进工程源码，此后组件与样式基线随项目自治；工程已有同职责组件时停靠交用户裁决，不静默覆盖。
3. **判据引用**：组件编写规范以 `references/composition-layer.md` 与对应栈参考为正源逐条适用；以下原型专属判据不生效：固定 Mock 数据与 mock 行数、page-plan 登记对账、jjspec 桥接、工程结构契约（原型目录、`p-01` 页面 ID、截图物证契约）、依赖禁令（状态管理/请求库/图表库按项目既有约定）。文案语言条照常生效（可见文案一律中文）。「禁随机数/当前时间/外部请求影响渲染」在本工作流只保留渲染确定性要求：禁随机数生成展示内容，当前时间与真实请求合法。`data-jjui-*` 锚点不作登记对账要求，判据中依赖锚点的交互特征（画布节点选中、Anchor 目标对应等）照常生效。
4. **修改前分析**：按 `references/page-splitting.md` 四层归属判定执行；真实工程 Service 层为真实 API 契约（接口定义 + 真实请求实现），非 mock 实现。
5. **数据层现状声明**：本技能暂无真实 API 数据层判据（loading/error/空态三态、鉴权、错误码处理）——涉及数据请求的实现遵循项目既有约定，不引入 mock 代替真实请求。
6. **实跑验证**：按项目启动方式实跑，逐页确认无控制台错误、页面不空白、交互可演示；升级依赖后重启 dev server 再验证（判据同工作流 A 第 8 步）。`check_prototype.py` 依赖 `.jjui/` page-plan 契约，不适用于本工作流。
7. **交付**：输出改动页面清单、已实现交互、未验证项；发现与判据冲突的组件库事实照常输出"规范坑回流清单"。

## 资源索引

| 资源 | 何时使用 |
|---|---|
| `references/composition-layer.md` | 实现页面、扩展组合组件或调整样式基线时 |
| `references/page-splitting.md` | 页面内四层拆分（Feature / Service 归属判定）或对既有页面增量修改前 |
| `references/prototype-contract.md` | 初始化、调整目录、manifest/page-plan/bridge 或锚点时；实跑截图与交付物证对账时 |
| `references/page-archetypes.md` | 做页面封闭清单或判定页面类型时 |
| `references/react-antd.md` | React 路线实现页面时 |
| `references/vue3-element-plus.md` | Vue 路线实现页面时 |
| `references/jjspec-adapter.md` | 准备交给 jjspec 或生成桥接文件时 |
| `assets/react-antd-template/` | React + Ant Design 原型初始化 |
| `assets/vue3-element-plus-template/` | Vue3 + Element Plus 原型初始化 |
| `scripts/init_prototype.py` | 从模板初始化可运行工程 |
| `scripts/check_prototype.py` | 工程结构、页面覆盖、锚点、路由和桥接层检查 |
| `scripts/evidence.py` | 交付前对账逐页基线截图（命名 + 非 0 字节） |
| `scripts/test_tools.py` | 修改脚本或契约后运行端到端回归 |

## 完成判据

- 页面计划 ↔ 页面文件 ↔ 路由注册一一对应。
- 菜单和入口真实可达，无死页面，无计划外菜单。
- 列表与详情按主从关系建模：详情页登记 `master_ref`，非导航型详情页不挂菜单（判据见 `references/composition-layer.md` 详情呈现段）。
- 静态文案有计划来源，动态数据在显式 `data-jjui-data` 区。
- Token 文件存在，组件库唯一，样式不绕过 Token。
- 每页有合法 `composition.recipe`，声明的组合层组件真实存在且被页面使用。
- 工程根无计划外条目：工具快照、会话目录（如 `.playwright-cli/`）不入工程，物证只落 `.jjui/reports/`。
- 桥接文件合法，无外部 CDN 运行依赖。
- 固定视口下逐页实跑无控制台错误。
- 通过 `check_prototype.py` 机械校验。
