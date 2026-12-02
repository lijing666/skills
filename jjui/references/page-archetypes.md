# 页面配方与组合基线

> 评估粒度是单页、区域、操作、状态和组合组件；不得用“典型后台”替代页面计划封闭清单。

## 页面配方

| recipe | 标准组合 | 注意 |
|---|---|---|
| `dashboard` | `JuiPageHeader` + `JuiMetricCard` + `JuiSectionCard` | 指标必须来自固定 Mock 数据 |
| `list` | `JuiPageHeader` + `JuiToolbar` + `JuiSectionCard` + `JuiStatusTag` | 不自动发明业务操作 |
| `detail` | `JuiPageHeader` + `JuiSectionCard` + `JuiStatusTag` | 可用页面或 Drawer，必须登记 `expected_entry` 与 `master_ref`（主从约束见 `composition-layer.md` 详情呈现段） |
| `form` | `JuiPageHeader` + `JuiSectionCard` + `JuiToolbar` | 新增/编辑用页面、Modal 或 Drawer 须显式登记 |
| `settings` | `JuiPageHeader` + `JuiSectionCard` | 不接真实保存逻辑 |
| `workspace` | `JuiPageHeader` + `JuiSectionCard` + `JuiToolbar` | 仅在确有需要时使用 |
| `canvas` | `JuiPageHeader` + 画布主编辑面 + 伴随面板 + 底部状态栏 | 图视图库单点豁免，禁卡片堆叠（见 `composition-layer.md` 编辑器型页面段） |
| `ide` | `JuiPageHeader` + 大纲树 + Tabs 编辑器 + 伴随面板 + 底部状态栏 | 三栏一体容器，禁卡片堆叠（见 `composition-layer.md` 编辑器型页面段） |

## 页面计划字段

每页至少登记：

| 字段 | 说明 |
|---|---|
| `id` | `p-01`、`p-02` 等稳定编号 |
| `slug` | 英文 kebab-case 短名 |
| `title` | 业务标题 |
| `route` | 渲染可达路由 |
| `file` | 页面源文件 |
| `expected_entry` | 预期到达方式 |
| `master_ref` | 主记录来源页 ID 或 `fixed:<数据集>`；约束见 `composition-layer.md` 详情呈现段 |
| `regions` | 页面区域与锚点 |
| `actions` | 可操作点与锚点 |
| `dynamic_regions` | 动态数据区、锚点与数据集 |
| `structural_texts` | 静态结构文案封闭清单 |
| `states` | 已实现状态 |
| `mock_dataset` | 固定数据集 |
| `mock_rows` | 该页表格数据集行数；含表格的页面必须登记，归类判据 = 页面有无新增类入口（有 → 须分页且 ≥ 25，无 → 才可进免分页白名单，判据见 `composition-layer.md` 表格段判定条） |
| `composition` | 页面配方与必需组合组件 |
| `acceptance` | 原型自验项 |

## 操作与状态

- 每个操作必须登记语义与锚点。
- 操作文案在登记时定稿：一律「动词 + 宾语」的业务语义命名（如「添加属性」「导入类型」），禁止附加「手工」「快速」「一键」「自动」等修饰语，禁止用「确定」「操作」等无语义词兜底；实现照登记文案落页面，不得擅自改名。
- 页面上每个可交互控件（按钮、输入框、选择器、开关等，含工具栏筛选控件）都必须是登记过的操作：带 `data-jjui-action` 锚点，且有前端状态变化或固定 Mock 反馈；机械校验按"控件数 ≤ 锚点数"对账。
- 跳转是操作的一种：用按钮或链接承载并登记锚点；禁止用输入框（如 `Input.Search` 的 `enterButton`）客串跳转按钮，placeholder 只写输入提示、不承载操作指引——跨页单源引用（如"边界由另一页约束"）用只读标签 + 登记过的跳转操作表达，不造死输入框。
- 原型操作只做前端状态变化或固定 Mock 反馈。
- 每页登记可采集状态；默认至少考虑 `default`、`loading`、`empty`。
- `error`、`disabled`、`permission-denied` 等状态无需求来源时不默认编造。

## 文案与数据分层

- 静态结构文案进 `structural_texts`。
- 动态数据文本放 `dynamic_regions`。
- 禁止使用 `Date.now()`、随机 ID、随机姓名或外部请求影响渲染。
- mock 数据须域自洽：为凑行数衍生扩充的 mock 行，各字段取值须在字段值域内——枚举、编号、标识列取值与种子行同域，禁止拼接页码/序号后缀制造域外变体（如 `major-6`、`B-2024-089-6`）；数值、日期列按字段业务口径生成，不得与种子行语义脱节（同一业务标识出现两种形态即违规）。此条属内容真实感，机械校验不覆盖，登记 mock 数据与巡检时人工对照种子行审查。

## 新增页面

1. 先改 `.jjui/page-plan.json`，登记配方和必需组件。
2. 新建页面文件与路由。
3. 使用组合层组件搭建骨架。
4. 补菜单或入口。
5. 加稳定锚点。
6. 重跑 `check_prototype.py` 和页面实跑。
