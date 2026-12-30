# AI_LOG.md — AI 协作记录

> 适用课程：《Java EE 及高级开发课程设计》  
> 项目：茶语时光 · 奶茶店点单与会员积分系统（<https://github.com/dkc0dkc/struts-dkc>）  
> 声明：凡属 L1（补全、报错解释、注释润色等）不逐条记录，已在 `README.md` 第七节声明；下表记录全部 **L2 实质性协作**（需求拆解、架构比选、数据库与接口设计、核心业务规则与 SQL、重构与部署方案），以及与课程 JavaEE8 基线冲突而被**拒绝**的 AI 建议。

- 记录人：董开程（24110741110）
- 工具：`通义灵码 2.x`（IntelliJ IDEA 2024.1 Ultimate 内，编码期）；`WorkBuddy`（需求/设计文档骨架、部署脚本、报告排版）
- 固定基线（每次 prompt 首句声明）：`JavaEE8 / javax.* / Tomcat 9 / JDK 8 / Maven 3.8+ / H2(MySQL 兼容) / Struts2 2.5.33`

---

## 一、协作记录（按时间倒序）

### 2026-12-28 · 补齐课程设计必备文档（README / AI_LOG / db / docs）

- **工具**：WorkBuddy
- **目的**：按《设计方案》表 3「仓库目录与必备文件」补齐仓库缺失的 README、数据库脚本、AI_LOG、需求文档、架构与数据库文档、接口清单，并核对文档与代码一致性。
- **提示要点**：① 先读仓库真实代码（23 个 Java 类、13 个 JSP、3 个 SQL）再写，不以报告为准；② 每条需求/接口/表必须给出代码位置；③ 不得修改 `src/` 任何源码；④ 文档里写明已知缺陷与技术债，不粉饰。
- **产出摘要**：`README.md`、`AI_LOG.md`、`DEPLOY.md`、`db/{schema,seed,init}.sql`、`docs/需求/需求规格说明书.md`、`docs/设计/{架构设计说明书,数据库设计说明书,接口清单}.md`、`docs/测试/测试用例集.md`、`deploy/deploy.ps1`。
- **采纳与修改**：AI 初稿中的 12 张表字段、状态机、积分规则均逐条与 `schema.sql`/`OrderService.java`/`MemberService.java` 核对后保留；删除了 AI 草拟的“多门店/优惠券/真实支付”等未实现功能（避免需求越界）；AI 原稿把数据库写成“MySQL 8”，据实改为“H2 2.2.224 嵌入式（MySQL 兼容语法）”并单列迁移说明。
- **对应提交**：`docs: 补齐课程设计必备文档（README/AI_LOG/db/docs）`

### 2026-12-03 · 重写实验六、实验七报告（真实搭档仓库与真实项目证据）

- **工具**：WorkBuddy
- **目的**：原实验六/七为示例稿（`partner-x`、`campus-book-exchange`、Docker Compose、Issue #12 均为占位），需按真实搭档仓库 `cy147123/struts-dome01` 与本仓库实际补齐。
- **提示要点**：① 只采用可核查的事实（README、commit、Issue、本机实测命令输出）；② 未取得证据的方向 B 结论不得写成“已成功”；③ 报告章节严格对齐《实验报告要求》。
- **产出摘要**：两份 docx 重写并替换（提交 `cacbcd6`）：实验六改用 NfMall（Spring Boot 2.7.18 WAR + MySQL + Redis）真实部署记录、预判卡点 vs 实际对照表；实验七改为 `dkc0dkc/struts-dkc`（Struts2 + H2）并如实标注方向 B 证据状态。
- **采纳与修改**：拒绝 AI 把“搭档复验成功”写成既成事实的措辞；改为“部分成功→已解决”并附交接材料清单；实验七部署决策说明压缩到 500 字以内。
- **重写时调整的核心指标**（回应评审「未说明具体修改点」）：① 占位事实替换为可核查证据——搭档仓库 `cy147123/struts-dome01`/NfMall、本人项目 `dkc0dkc/struts-dkc`、真实 commit 与本机实测命令输出；② 实验六新增「预判 3 卡点 vs 实际」4×4 对照表与 DEPLOY.md 评分（4.5/5）；③ 实验七改为真实奶茶店项目，部署决策说明压缩至 ≤500 字并如实标注方向 B「部分成功→已解决」；④ 全部截图改为真实浏览器访问截图（MD5 校验 docx 内嵌图片），不画 UI 插画；⑤ 报告章节、表头与《实验报告要求》《实验作业格式》逐项对齐。
- **对应提交**：`cacbcd6` `docs: 按实验要求重写实验六、实验七报告`

### 2026-12-02 · 上传实验报告至仓库

- **工具**：GitHub 网页上传（非 AI 生成内容）
- **目的**：将实验一至实验八 8 份 docx 纳入版本管理。
- **产出摘要**：提交 `5af0a52` `Add files via upload`，新增 8 份实验报告。
- **采纳与修改**：报告内容为本人整理，AI 仅参与部分措辞润色（L1）；其中实验六、七随后于 12-03 按真实项目重写。

### 2026-11-05 20:03 · 修复菜单自动升级的自增 ID 错位

- **工具**：通义灵码 2.x
- **目的**：旧库菜单升级后 `product_spec.product_id`、`stock.product_id` 与 `product.id` 对不上，规格和库存挂到错误饮品上。
- **提示要点**：给出 `DB.init()` 重建菜单的代码，要求说明 H2 中 `ALTER TABLE ... ALTER COLUMN id RESTART WITH 1` 的正确写法，以及如何避免每次启动都重建。
- **产出摘要**：重置 `category/product/product_spec/stock` 四表自增；新增 `meta` 表与 `meta.menu='v2'` 版本标记；`schema.sql` 补 `image` 列并按名称回填。
- **采纳与修改**：AI 首版建议“启动时总是清空重建菜单”，被否决——会清掉管理员自建菜单；改为版本标记只在 `!= 'v2'` 时升级。`MERGE INTO meta(k,v) KEY(k)` 语法经 H2 2.2.224 实测确认。
- **对应提交**：`87e0668` `Fix menu auto-upgrade: reset identities and use version marker so specs/categories align`

### 2026-11-05 19:21 · 修复支付跳转参数 + 角色导航 + 旧库补图

- **工具**：通义灵码 2.x
- **目的**：会员在「我的订单」点支付后跳回管理端订单页；管理员登录后仍看到用户端菜单；旧库饮品无图。
- **提示要点**：① Struts2 `redirectAction` 带参数的正确写法；② 按 `#session.loginAdminName` / `loginMemberName` 分流导航；③ 用 `ALTER TABLE ... ADD COLUMN IF NOT EXISTS` 兼容旧库。
- **产出摘要**：`OrderAction.pay/cancel` 增加 `from=my` 分支返回 `user` 结果；`_header.jsp` 三态导航；`schema.sql` 幂等补 `image` 列并回填 5 款经典饮品图。
- **采纳与修改**：AI 建议用拦截器（Interceptor）统一做权限守卫，评估后未采纳——项目规模小，`LoginAction.requireAdmin()` 显式调用更直白、易核查；仅保留 Action 内守卫。
- **对应提交**：`d31ca5e` `Fix pay redirect param; role-based nav with admin login; auto-upgrade old DB menu with per-product images`

### 2026-11-05 18:58 · 区分用户端/管理端导航，个人中心含会员等级与评价

- **工具**：通义灵码 2.x
- **目的**：补全「个人中心」：会员等级、积分、历史订单、我的评价；评价入口只在已完成订单出现。
- **提示要点**：给出 `member`、`orders`、`review` 三表，要求生成等级规则（普通 / 银卡 ≥100 / 金卡 ≥500）与“每单仅评一次”的校验，并保持 javax / Struts2 标签写法。
- **产出摘要**：`profile.jsp`、`review.jsp`、`ReviewAction`、`ReviewService.save()`（`FOR UPDATE` 锁订单行，校验归属/状态/是否已评）；`_header.jsp` 按身份渲染两组菜单。
- **采纳与修改**：AI 初版只在页面用 JS 隐藏评价按钮做限制，被要求把校验下沉到 `ReviewService.save` 服务端；星级范围（1–5）也补在服务端校验。
- **对应提交**：`0ad17a6` `Separate user/admin nav, personal center with member level & reviews, expanded menu with images`

### 2026-11-05 17:51 · 用户端：注册/登录、支付页、我的订单、结算跳转

- **工具**：通义灵码 2.x
- **目的**：打通“浏览 → 加购 → 下单 → 支付 → 我的订单”会员主流程。
- **提示要点**：① 用 `SHA-256` 加盐存储会员口令，不存明文；② 已登录用户下单归属以 session 为准；③ 支付时可用积分抵扣券，实付 1 元 = 1 积分。
- **产出摘要**：`LoginAction`（doLogin/doRegister/doAdminLogin/logout/bindSession）、`OrderAction.payPage/myOrders/pay/cancel`、`pay.jsp`、`my-orders.jsp`、`login.jsp`；`MemberService` 增 `register/login/adminLogin`。
- **采纳与修改**：AI 生成的 `register` 未校验手机号格式与重复，手工补 `\\d{6,20}` 与唯一性检查；AI 建议把 `memberId` 由前端 JSON 传入，改为“若 session 有登录会员，一律以 session 的 id 覆盖”，防代下单到他人账户。
- **对应提交**：`a4d8832` `User-side frontend: member register/login, payment page, my orders, checkout redirect`

### 2026-11-05 16:53 · 会员积分手工调整（含流水）+ 规格杯型下拉

- **工具**：通义灵码 2.x
- **目的**：管理员可手工加分/扣分并留下可审计的 `point_log`；新增规格时从「中杯/大杯」下拉选择而非手输。
- **提示要点**：要求扣分不得透支、扣分与写流水在同一事务内，`SELECT ... FOR UPDATE` 锁会员行。
- **产出摘要**：`MemberService.adjustPoints()`（校验余额 → 更新积分 → 写 EARN/REDEEM 流水）、`point_log` 表、`member.jsp` 调整表单；`menu.jsp` 规格下拉。
- **采纳与修改**：AI 给出“先查余额再更新”的两条独立 SQL，被改为 `FOR UPDATE` 行锁 + 同事务，避免并发扣成负数；流水 `points` 存带符号值（扣分为负）。
- **对应提交**：`b5adbc6` `Member: manual points add/deduct with audit log; Menu: cup-size dropdown for new spec`

### 2026-11-05 16:41 · 点单页分类侧栏布局

- **工具**：通义灵码 2.x
- **目的**：点单页从纵向列表改为“左侧分类栏 + 右侧饮品卡片网格”。
- **提示要点**：只改 `order.jsp` 布局与 `style.css`，不改后端字段；保持 Struts2 `s:iterator` 与 `simple` 主题。
- **产出摘要**：分类锚点滚动、卡片栅格、加购按钮事件与原有购物车 JS 对接。
- **采纳与修改**：AI 建议引入 Bootstrap 做栅格，未采纳（增加外部 CDN 依赖，离线答辩环境不可用）；改用原生 CSS Grid。
- **对应提交**：`a176445` `Order page: category sidebar layout and wider container; more breathing room in menu admin`

### 2026-11-05 16:23 · 界面改版：主题色、头图、产品图

- **工具**：通义灵码 2.x
- **目的**：统一视觉风格，菜单/点单页展示饮品图片。
- **提示要点**：给出 `img/` 下 16 张图片文件名，要求生成卡片与头图样式，图片路径走 `${pageContext.request.contextPath}/img/…`。
- **产出摘要**：`style.css` 重写（574 行）、`_header.jsp` 品牌区、`menu.jsp/order.jsp` 图片渲染、`product.image` 字段。
- **采纳与修改**：AI 初稿把图片路径写成绝对路径 `/img/…`，会导致上下文 `/tea-shop` 下 404，改为带 `contextPath`；删去 AI 生成的在线字体引用，避免断网答辩页面错版。
- **对应提交**：`e0c1add` `UI overhaul: modern theme, hero banner, product images for menu/order pages`

### 2026-11-03 20:56 · 项目初始化：Struts2 骨架 + 核心点单闭环

- **工具**：通义灵码 2.x
- **目的**：搭出 Maven war 骨架（`javax.servlet-api` 4.0.1 provided、Struts2 2.5.33、H2 2.2.224），完成菜单/点单/下单/支付/取消的最小闭环与 12 张表。
- **提示要点**：显式声明“JavaEE8、javax 包、外置 Tomcat 9、JDK 8、Maven war”，要求用原生 JDBC + `PreparedStatement`，服务端按 `product_spec` 计价，下单要校验并扣减库存。
- **产出摘要**：`pom.xml`、`web.xml`、`struts.xml`、`DB.java`、`InitListener`、10 个 model、5 个 service、6 个 Action、12 个 JSP、`schema.sql/menu.sql/data.sql`。
- **采纳与修改**：AI 首轮输出 `jakarta.servlet.*` 与“建议 Tomcat 10 / Spring Boot 3”，**全部拒绝**并改回 `javax.*`；AI 的库存扣减 SQL 为 `UPDATE stock SET quantity=quantity-? WHERE product_id=?`，增加 `AND quantity>=?` 条件并检查影响行数，防超卖；AI 建议用字符串拼接 SQL，改为全部 `PreparedStatement` 占位符。
- **对应提交**：`4bb3e6b` `Initial commit: Struts2 tea shop demo`

---

## 二、未采纳的 AI 建议汇总（含原因）

| 编号 | AI 建议 | 不采纳原因 | 我的处理 | 对应记录 |
|---|---|---|---|---|
| R1 | 使用 `jakarta.servlet.*`、升级 Tomcat 10 / Spring Boot 3 | 违反课程 JavaEE8（`javax.*`）+ 外置 Tomcat 9 基线，`javax` 与 `jakarta` 不兼容，且会推翻已有 Servlet/JSP 结构 | 全项目统一 `javax.*`；pom 固定 `javax.servlet-api 4.0.1 provided`、Struts2 2.5.33 | 2026-11-03 / 11-05 |
| R2 | 用 MyBatis / JPA 重写持久层 | 课程未要求，新增依赖与映射配置；当前 SQL 简单，JDBC + 事务边界可控可查 | 保持原生 JDBC，`Connection` 在 Service 层开闭 | 2026-11-03 |
| R3 | 用 Docker Compose 跑 Tomcat + MySQL 双容器 | H2 嵌入式随 war 启动，演示环境零外部依赖；答辩机无法保证可拉取镜像 | 单 war + 内嵌 H2；MySQL 仅给出迁移说明 | 文档阶段复核 |
| R4 | 库存扣减用“先查后改”两条 SQL | 并发下会超卖，且非原子 | 改为带 `quantity>=?` 的条件更新 + 校验影响行数，整单一个事务 | 2026-11-03 |
| R5 | 每次启动清空重建菜单以“自动升级” | 会清掉管理员自建菜单与库存配置 | 引入 `meta.menu='v2'` 版本标记，仅在版本不符或空库时重建 | 2026-11-05 20:03 |
| R6 | 引用 Bootstrap / 在线字体 CDN 做页面布局 | 离线答辩环境不可用，且偏离课程“原生 JSP/CSS”要求 | 原生 CSS Grid/Flex，输出 574 行 `style.css` | 2026-11-05 16:23 / 16:41 |
| R7 | 页面 JS 隐藏按钮做权限控制 | 前端隐藏不构成权限校验 | 权限在 Action（`requireAdmin()`）与 Service 双重校验，JS 仅做体验 | 2026-11-05 17:51 / 18:58 |
| R8 | 信任前端提交的 `memberId` / 金额 | 可越权下单到他人账户、可篡改价格 | 登录态以 session 的 `loginMemberId` 覆盖；金额由服务端查 `product_spec` 计算 | 2026-11-05 17:51 |

---

### 2026-12-30 · 按课程评审平台两轮评语修正项目（文档一致性 + 代码结构 + 提交规范）

- **工具**：WorkBuddy
- **目的**：回应评审平台对 `bc553bb` 的两轮评语，逐条消除「文档与代码不一致 / 架构图缺图片 / 数据库脚本重复 / 方法过长 / 提交与分支规范」等问题。
- **提示要点**：① 每条评语先与 `struts.xml`/Java/SQL 实际核对，不盲从误判（如「30 vs 28 个 action」经核为 30=30，系静态统计漏计）；② 保持对外行为与事务边界不变；③ 改后编译打包 + H2 RunScript 幂等实测验证。
- **产出摘要**：
  1. 架构图：将 4 张 Mermaid 图渲染导出 PNG 至 `docs/design/images/`，并在架构说明书嵌入引用（修复 Spring/Sequence 图内联 `;` 导致的渲染语法错误）；
  2. 文档一致性：README 补充 `_header.jsp` 三分支导航权限控制代码片段，修正「支付订单」积分抵扣券措辞（系统用预置规则、无自定义生成券界面）；接口清单追加 30 个 `<action>` 逐条核对表；数据库说明书补充 `point_log` 7 列核对说明与会员等级计算规则；
  3. 数据库脚本：`data.sql` 定为会员/规则唯一权威源，`db/seed.sql` 与之同源，`db/init.sql` 由 schema+seed 重生成；全部 INSERT 改为幂等（表空才导入 / `WHERE NOT EXISTS`），连续 3 次 RunScript 无重复数据；
  4. 代码结构：`MemberService` 拆分 `applyPointsDelta`（余额变更）与 `recordPointLog`（流水记录）两个单一职责方法；`OrderService.create` 由 113 行拆为 `calculatePrice`/`checkInventory`/`deductInventory`/`saveOrder`/`warnLowStock` 五个自注释子方法；
  5. 提交规范：采用 `类型(模块): 描述` 格式，并在 `feature/points-exchange` 分支开发后通过 PR 合并。
- **采纳与修改**：拒绝为迎合评审「28 个 action」而删改正确的 `struts.xml`/接口清单，改为补充逐条核对表澄清；拒绝引入「生成兑换券」新界面（超出已冻结需求），改为修正 README 不实措辞；重构后 `mvn clean package` 通过（war 32 MB），H2 建库幂等实测通过。
- **对应提交**：见 `git log`（2026-12-30 系列规范化提交）

## 三、记录与提交的对应关系

| 时间 | 提交 | 摘要 | 本日志条目 |
|---|---|---|---|
| 2026-11-03 20:56 | `4bb3e6b` | Initial commit: Struts2 tea shop demo | 2026-11-03 |
| 2026-11-05 16:23 | `e0c1add` | UI overhaul: theme, hero, product images | 2026-11-05 16:23 |
| 2026-11-05 16:41 | `a176445` | Order page: category sidebar layout | 2026-11-05 16:41 |
| 2026-11-05 16:53 | `b5adbc6` | Member manual points + spec dropdown | 2026-11-05 16:53 |
| 2026-11-05 17:51 | `a4d8832` | User-side register/login/pay/my-orders | 2026-11-05 17:51 |
| 2026-11-05 18:58 | `0ad17a6` | Separate user/admin nav, profile, reviews | 2026-11-05 18:58 |
| 2026-11-05 19:21 | `d31ca5e` | Fix pay redirect, role nav, DB menu auto-upgrade | 2026-11-05 19:21 |
| 2026-11-05 20:03 | `87e0668` | Fix menu auto-upgrade identity/version marker | 2026-11-05 20:03 |
| 2026-12-02 20:03 | `5af0a52` | Add files via upload（8 份实验报告） | 2026-12-02 |
| 2026-12-03 17:15 | `cacbcd6` | 重写实验六、实验七报告 | 2026-12-03 |
| 2026-12-28 | 见 `git log` | 补齐 README/AI_LOG/db/docs 等课程设计必备文档 | 2026-12-28（文档） |

> 说明：11-03 至 11-05 的集中提交是项目首版功能迭代（本地开发后按功能拆分推送），此后文档与报告按课程节点继续提交，完整历史可用 `git log` 核查；`AI_LOG.md` 中每条的“对应提交”均可定位到同一仓库的 commit。
