# 技能规则 — Java 后端编码纪律

> 定位：规则库（非流程包）。约束 AI agent 编写 Java 后端代码时的落位、分层与写法。基准栈：Spring Boot 3 + JUnit 5，ORM 不限（JPA / SQL 映射型均适用，持久层规则按项目既定 ORM 消费）；迁移用 Flyway/Liquibase。Maven/Gradle 皆可；Micronaut/Quarkus 项目规则同样适用，仅工具名替换。每条规则带违反后果。
>
> 消费契约（两场景）：①新项目编写 Java 后端模块时，②规则先行将本库全量落为**该后端模块 AGENTS.md** 的 R 规则主体（技术栈版本锁定与命令区由项目补齐，多模块出现重复条目时由用户决定是否上移根级）；②已有项目未做接入体检 = 本库不消费——不落盘、不直读、不据此重构存量代码，规则缺口仅在产物建议区记录（保持项目原行为）；已做接入体检的项目经 AGENTS.md 常驻消费。

---

## 1. 模块组织

- **R-1 业务按域分包（package-by-feature）**：业务能力按域纵向聚合到 `com.<org>.<app>.<域>/`，包内自包含 controller（HTTP 映射）、service（本模块的业务操作定义）、repository（数据访问）、dto（域模型）；复杂域按需长出 `domain/` 子包。禁止按技术横切组织业务代码（全局 controller 包、全局 service 包）；新增端点落位按资源域判断（如 orders、payments 一域一个 controller），不按需求卡或页面名。
  违反 = 单文件膨胀，一次需求改动要跨十几个包找落点，接口文档漏端点。

- **R-2 DTO 与 Entity 分离、契约单源**：对外契约用 DTO 落位——跨域共用 DTO 落 common 包；**持久层对象禁止出 service 层**，controller 与响应体一律消费 DTO，禁止 Entity 直接序列化给前端；同一 DTO 禁止在两处各留一份。
  违反 = Entity 直接暴露引发懒加载序列化异常、敏感字段泄露、表结构与 API 契约焊死（Java 生态最常见契约破口）。

- **R-3 外部依赖面向接口**：业务代码依赖外部能力（存储、第三方服务、模型调用）时，先定义接口，业务只依赖接口；具体实现（适配器）只在装配层（`@Configuration` 配置类或自动装配条件注解）绑定。Spring 依赖注入天然支持此模式——禁业务类直接 `new` 具体实现。
  违反 = 业务代码焊死具体实现，换数据库/换供应商/测试替身都要全仓改代码。

## 2. 依赖方向

- **R-4 模块依赖单向且显式**：包/模块间默认禁止互相依赖，确需依赖的边显式声明（Maven/Gradle 多模块时写在模块构建文件；单体内用 ArchUnit 分层合同固化）；新增跨域 import 前先查合同，未声明 = 先决策是否真需要这条边，需要则改合同，不需要则换落位。用 ArchUnit 测试执法（分层规则 + 禁环），进入常规回归。
  违反 = 隐式耦合网与循环依赖，任何模块重构引发雪崩。

## 3. HTTP 层

- **R-5 Controller 只做 HTTP 映射**：controller 方法体只允许四步——参数解析（`@RequestParam`/`@PathVariable`/`@RequestBody`）→ 调用 service → 错误映射 → 响应组装。状态推导、文案、数据拼装等业务逻辑一律下沉 service。评审判据：方法体超出四步即驳回。
  违反 = 同一逻辑在 HTTP 面和定时任务/消息消费面各写一份，必然漂移。

- **R-6 Controller 禁直连持久层**：禁止 controller 注入 Repository / EntityManager / JdbcTemplate 直接读写数据绕过 service；service 缺方法时先补公开 API 再消费。
  违反 = 业务校验与事务被绕过（Java 生态最常见的分层破口，图省事一注到底）。

- **R-7 错误契约统一**：业务异常用统一业务异常类（如 `BizException(code, message)`），全局经 `@RestControllerAdvice` + `@ExceptionHandler` 映射到统一 ErrorResponse（code + message + HTTP status）；禁止逐 controller 复制 try/catch 样板，禁止把堆栈原文吐给前端。
  违反 = 前端无法按 code 分型，错误结构随人漂移。

- **R-8 枚举与展示标签单源**：封闭值域（状态、类型、类别）用 Java enum 唯一定义（enum 内带 label 字段承载中文标签）；比较与分支用枚举成员，禁止裸字符串/魔数判断；前端下拉等静态 options 从生成契约消费，禁止在前端硬编码字面量 options。
  违反 = 前后端值集漂移，`"PAID"`/`"payed"` 类拼写不一致导致匹配失败。

## 4. 持久层

- **R-9 ORM 层禁方言构造，数据访问走统一数据访问层**：数据访问优先用 ORM 的声明式/派生查询能力（如 JPQL 与方法名派生、mapper 声明式参数绑定），新代码一律经项目既定的统一数据访问层表达（如 Spring Data JPA repository、MyBatis mapper）；手写 SQL 集中到专用数据访问层方法并注明不可替代原因，禁止散布进业务代码，业务代码禁散 SQL 拼接与裸 JDBC，存量手拼 SQL 触碰即迁；数据访问层禁止出现数据库特有语法（`ON DUPLICATE KEY UPDATE`、`ON CONFLICT`、方言函数混写）。
  违反 = 存储引擎可替换性失守，拼接 SQL 与 ORM 双轨并存，注入面与漂移面双增，换库 = 全仓重写。

- **R-10 禁方言 UPSERT，判存后写**：幂等写与覆盖写不走方言 upsert 语法，一律同一事务内先判存在再 insert 或 update，并发冲突用唯一约束异常捕获转更新兜底（例：JPA 的 `save()` 本身是 merge 语义，无需手写 upsert SQL）。
  违反 = 方言依赖进入表达层，写法双轨漂移。

- **R-11 持久层对象规范**：持久层对象（如 JPA Entity、DO）按业务聚合拆文件；禁止预留空占位对象；多租户产品的业务表唯一键带租户列定界；DTO 字段与持久层对象显式映射（如 MapStruct 或手写 converter），禁止整对象反射拷贝。
  违反 = 表声明堆积成单文件，租户数据越界串读。

- **R-12 状态转移防并发跳变**：状态转移类更新必须防并发——标准做法是乐观锁版本号（如 `@Version`，更新时校验版本号），或条件更新 `UPDATE ... WHERE status = <期望前态>`；禁止无条件覆盖状态字段。
  违反 = 并发请求跳过状态机（两次请求把同一工单从 pending 直接推到 done）。

- **R-13 事务边界对齐业务操作**：`@Transactional` 注在 service 层业务方法上，一次业务操作内的多表写入在同一事务提交；禁止 controller 上开事务；禁止循环内逐条无事务包裹地 save。**警惕同类自调用陷阱**：同类内部方法调用不走 Spring 代理，`@Transactional` 静默失效——跨方法事务必须经注入的 bean 调用，或拆分到独立 bean。
  违反 = 部分写入产生脏状态；自调用陷阱导致事务「看起来有、实际没有」，事故最难归因。

## 5. 迁移

- **R-14 DDL 只发生在迁移脚本**：表结构变更只走迁移工具版本链（如 Flyway/Liquibase，按版本接链命名，如 `V<版本>__<描述>.sql`）；生产环境禁止框架级自动建表/自动改表（如 `hibernate.ddl-auto=update/create`）；测试夹具不建表，与生产同走迁移链。
  违反 = 框架自动建表与迁移脚本双源打架，环境间 schema 漂移无法追溯。

## 6. 测试

- **R-15 测试装配走生产同源链**：需要数据面或 HTTP 面的测试走生产同源装配（`@SpringBootTest` 全上下文或 `@WebMvcTest` 切片测试走真实 bean 装配），集成层用 Testcontainers 起真实数据库；预置数据走业务 service 或 API，禁止测试直插数据库表绕过业务逻辑。
  违反 = 测试证明的路径与生产不同源，测试绿不证明生产行为。

- **R-16 测试分包即层级**：测试在 `src/test/java` 按域分包；单元测试（不起 Spring 上下文，纯 Mockito）与集成测试（`@SpringBootTest` + Testcontainers）按命名或 `@Tag` 分层；单元测试禁止夹带集成行为（起上下文、连数据库）。E2E 一般落前端工程，后端测试不设 e2e 层。
  违反 = 层级失真，单测慢化（起一次 Spring 上下文秒级起）、集成漏测。

- **R-17 测试代码只落 test source set**：测试代码、夹具与测试辅助工具一律写在 `src/test/java`；禁止在 `src/main/java` 夹带测试类、自测 `main` 方法或示例脚本。
  违反 = 测试混进发布产物，构建产物被污染。

- **R-18 测试禁真实网络**：外部 HTTP 依赖用 Mockito/WireMock 替身，测试不打真实网络；Testcontainers 仅限集成层的本地容器。
  违反 = CI 不确定、离线不可跑、测试费用不可控。

## 7. 配置

- **R-19 env 只放秘密与引导项**：环境变量只存放凭据与最小引导事实（profile 选择）；其余运行配置进 `application.yml` + Spring profile；同一配置项禁止双处定义。
  违反 = 配置来源不可追溯，排障时不知道哪个值生效。

- **R-20 业务代码禁散读配置**：业务代码禁用 `@Value` 逐点散落注入和 `System.getenv` 直读，统一经 `@ConfigurationProperties` 类型安全绑定成配置类消费；缺配置或非法配置启动即失败（Fail Fast），不静默回落默认值。
  违反 = 配置绕过校验链，拼写错误静默生效（`@Value` 打错 key 启动不报错、运行期才炸）。

## 8. 领域建模

- **R-21 领域敏感量禁浮点**：金额/数量/权重等领域敏感量禁用浮点类型——整数最小单位 + 单位枚举（如支付=分、重量=克），或 BigDecimal 显式定 scale 与舍入方式；哪些量敏感、最小单位、精度与舍入方式由项目 AGENTS.md 定义。
  违反 = 浮点误差进入对账与聚合，金额类字段成为资金事故源。
