# 茶语时光（TEA TIME）奶茶店点单与会员积分系统

> Java EE 及高级开发课程设计 · 个人项目  
> 仓库：<https://github.com/dkc0dkc/struts-dkc.git>　|　分支：`main`

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 班级 | 董开程 / 24110741110 / 24 软件工程 2 班 |
| 题目 | 奶茶店点单与会员积分系统（在线点单 + 会员积分 + 门店后台） |
| 抽题编号 | 以第 1 周问卷星抽题记录及《选题确认单》为准 |
| 一句话描述 | 顾客在线选杯型下单，门店管理菜单/库存并完成出杯，会员消费累计积分、支付时可用积分抵扣、完成后可评价。 |
| 当前版本 | v1.0（课程设计答辩版本） |

---

## 一、功能概览

系统分**游客 / 会员 / 管理员**三种身份，导航随登录身份切换（`_header.jsp`）。

导航栏权限控制实现于 `src/main/webapp/WEB-INF/jsp/_header.jsp`，依据 `session` 中三个键做三分支渲染，只显示当前身份可见的入口：

```jsp
<s:if test="#session.loginAdminName != null">        <%-- 管理员：菜单/订单/会员积分/库存 --%>
    … menu.action / orders.action / member.action / stock.action …
</s:if>
<s:elseif test="#session.loginMemberName != null">   <%-- 会员：点单/我的订单/个人中心 --%>
    … order.action / my-orders.action / profile.action …
</s:elseif>
<s:else>                                             <%-- 游客：仅点单 + 登录/注册入口 --%>
    … order.action + login.action …
</s:else>
```

对应的服务端守卫在 `LoginAction.requireAdmin()` 与各管理端 Action：未登录管理员访问管理端时写 `session.flashError` 并 `redirectAction login`，前端导航隐藏与服务端校验形成双重权限控制。

### 用户端

| 功能 | 入口 | 说明 |
|---|---|---|
| 浏览菜单并点单 | `/order.action` | 左侧分类栏 + 饮品卡片，按「饮品 → 规格（中杯/大杯）」加入购物车；游客也可下单 |
| 注册 / 登录 | `/login.action` | 手机号 + 密码注册（密码 ≥ 6 位，手机号为 6–20 位数字，手机号唯一）；登录后自动回到点单页 |
| 支付订单 | `/pay.action?id=订单ID` | 选择支付方式（模拟）；会员可选系统预置的积分抵扣规则（5 元券 200 分 / 15 元券 500 分）抵扣，支付成功按实付金额累计积分 |
| 我的订单 | `/my-orders.action` | 仅显示当前登录会员名下订单，可继续支付或取消待支付订单 |
| 个人中心 | `/profile.action` | 会员等级（普通 / 银卡 ≥ 100 分 / 金卡 ≥ 500 分）、积分余额、历史订单、我的评价 |
| 订单评价 | `/review.action?orderId=订单ID` | 仅**已完成**订单可评价一次，1–5 星 + 文字说明 |

### 管理端（需管理员登录）

| 功能 | 入口 | 说明 |
|---|---|---|
| 菜单管理 | `/menu.action` | 分类 / 饮品 / 规格的增删改；饮品可上架/下架；删除饮品或分类会级联清理规格与库存绑定 |
| 订单管理 | `/orders.action` | 按状态筛选订单；对待支付订单可代支付/取消，对已支付订单执行「完成（出杯）」 |
| 会员积分 | `/member.action` | 会员档案维护、手工加减积分（写流水，扣分不得透支）、按兑换规则核销积分 |
| 库存管理 | `/stock.action` | 原料档案、补货；低于阈值自动进入低库存预警；下单扣减后也会返回预警提示 |

### 核心业务规则（实现位置）

1. **服务端计价**：价格一律取自 `product_spec.price`，不信任前端传入金额（`OrderService.create`）。
2. **下单事务**：算价 → 库存校验 → 条件扣减 → 写订单与明细 → 低库存预警，任一环节失败整体回滚（`OrderService.create`，`setAutoCommit(false)` + `rollback()`）。
3. **每卖 1 杯，绑定该饮品的每条库存各扣 1**；通用原料（`product_id IS NULL`，如杯子、吸管）不自动扣减。
4. **库存不足不下单**：扣减语句带 `WHERE product_id=? AND quantity>=?` 条件更新兜底，影响行数为 0 即判定失败，防止并发超卖。
5. **订单状态机**：`CREATED（待支付）→ PAID（已支付）→ COMPLETED（已完成）`，或 `CREATED → CANCELLED（已取消）`；仅待支付可支付/取消，取消时回滚库存；仅已支付可完成（`OrderService.pay / complete / cancel`）。
6. **积分**：支付成功按实付金额累计积分，**实付 1 元 = 1 积分（向下取整）**，同时写 `point_log` 流水；抵扣规则由 `redeem_rule` 表预置（200 分抵 5 元、500 分抵 15 元），支付页选券或管理端会员积分页「积分兑换」按规则核销时均校验余额并扣减，抵扣后金额不为负（**系统使用预置规则，不提供自定义生成兑换券界面**）。
7. **评价**：仅订单所属会员、仅 `COMPLETED` 状态、每单一次（`ReviewService.save`，行锁 `FOR UPDATE`）。
8. **权限守卫**：管理端 Action 统一调用 `LoginAction.requireAdmin()`，未登录管理员时写 `flashError` 并跳转登录页；用户端订单只按会话中的 `loginMemberId` 过滤，防越权看单。
9. **演示数据自动升级**：启动时若 `meta.menu != 'v2'`，清空并重建菜单、规格、库存，重置自增 ID 后导入 `menu.sql`，保证硬编码的 `product_id/category_id` 对齐。

---

## 二、技术栈

| 层次 | 选型 | 版本 / 说明 |
|---|---|---|
| 语言与基线 | Java EE 8（`javax.*`） | JDK 8，`maven.compiler.source/target = 8`；**不使用 `jakarta.*`** |
| Web 层 | Struts 2 + JSP（`s:` 标签，simple 主题） | `struts2-core 2.5.33`；`StrutsPrepareAndExecuteFilter` 拦截 `/*` |
| Servlet API | `javax.servlet-api` 4.0.1（provided） | 由 Tomcat 9 提供；`javax.servlet.jsp-api 2.3.3` |
| 持久层 | 原生 JDBC（`PreparedStatement` + 事务） | 无 ORM，SQL 集中在 `com.tea.service` / `com.tea.db` |
| 数据库 | **H2 2.2.224 嵌入式文件库** | `jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE`，免安装、随应用启动；SQL 为 MySQL 兼容风格，迁移说明见 `docs/设计/数据库设计说明书.md` |
| JSON | Jackson `databind 2.15.2` | 下单接口 `order-create.action` 的请求/响应 |
| 构建与部署 | Maven（`packaging=war`，`finalName=tea-shop`） | `maven-war-plugin 3.4.0`；产物 `target/tea-shop.war`（约 31 MB，含 16 张饮品图） |
| 运行容器 | Apache Tomcat 9 | 实测 9.0.121；**不兼容 Tomcat 10+**（包名 `javax` → `jakarta`） |

> 关于课程基线中的 MySQL 8：本项目演示环境使用与 MySQL 语法兼容的 H2 文件库，原因是单机演示零安装、随 war 即启即用；三张建表/种子脚本同时给出 MySQL 8 迁移改法（`docs/设计/数据库设计说明书.md` 第 7 节），未引入任何 MySQL 专有存储过程或触发器。

---

## 三、目录结构

```
struts-dkc/
├── pom.xml                      Maven 配置（war、finalName=tea-shop、JDK 8）
├── README.md                    本文件：题目、技术栈、运行步骤、AI 声明
├── AI_LOG.md                    AI 协作记录（时间/工具/目的/提示要点/产出/采纳与修改）
├── DEPLOY.md                    部署说明（环境前提、构建、部署、验证、故障分支）
├── .gitignore                   排除 target/、IDE 配置、data/、*.mv.db
├── db/                          数据库脚本（与 src/main/resources 同名脚本一致）
│   ├── schema.sql               表结构（12 张表，幂等）
│   ├── seed.sql                 初始化数据（4 分类 / 14 饮品 / 27 规格 / 20 库存 / 2 会员 / 2 兑换规则）
│   └── init.sql                 一键建库（schema + seed）
├── docs/
│   ├── 需求/需求规格说明书.md      边界、角色、用例图、用例描述、功能与非功能清单、验收标准
│   ├── 设计/架构设计说明书.md      分层/模块/部署图、关键决策 ADR、与代码一致性核对
│   ├── 设计/数据库设计说明书.md    E-R、12 张表字段与约束、状态机、初始化顺序、迁移说明
│   ├── 设计/接口清单.md           全部 Action 路由、参数、返回、权限与错误码
│   └── 测试/测试用例集.md          按业务规则编排的用例与预期结果
└── src/main/
    ├── java/com/tea/
    │   ├── db/DB.java           连接获取、初始化（schema → menu → data）、资源读取
    │   ├── model/               10 个实体：Category/Product/ProductSpec/Stock/Member/
    │   │                        Order/OrderItem/PointLog/RedeemRule/Review
    │   ├── service/             5 个业务服务：MenuService/OrderService/MemberService/
    │   │                        StockService/ReviewService（SQL 与事务边界都在这一层）
    │   └── web/                 7 个类：InitListener（启动初始化）+ 6 个 Action
    │                            （Login/Menu/Order/Member/Stock/Review）
    └── webapp/
        ├── index.jsp            重定向到 /order.action
        ├── style.css            全站样式
        ├── img/                 16 张饮品/头图 PNG
        └── WEB-INF/
            ├── web.xml          Struts2 过滤器与欢迎页
            └── jsp/             12 个页面：order/login/pay/my-orders/profile/review/
                                 menu/orders/member/stock + _header/_footer
```

规模：23 个 Java 类、13 个 JSP、3 个 SQL、16 张图片、1 个 CSS；`mvn clean package` 产出可部署 war。

---

## 四、运行步骤（他机复现）

### 1. 环境前提

| 项 | 要求 | 本文验证环境 |
|---|---|---|
| JDK | 8（≥ 8 即可，但请保持 8 以匹配 `javax` 基线） | JDK 1.8.0 |
| Maven | 3.8+ | 3.8.9 |
| Tomcat | **9.x**（不能用 Tomcat 10+） | 9.0.121 |
| 数据库 | 无需安装（H2 随 war 内置） | H2 2.2.224 |
| 端口 | 8080（默认 `server.xml`） | 8080 |

### 2. 构建

```bash
git clone https://github.com/dkc0dkc/struts-dkc.git
cd struts-dkc
mvn -B clean package -DskipTests
# 产物：target/tea-shop.war（约 31 MB）
```

### 3. 部署到 Tomcat 9

```bash
# 方式 A：拷贝 war 到 webapps（推荐）
cp target/tea-shop.war "$CATALINA_HOME/webapps/"
"$CATALINA_HOME/bin/startup.sh"     # Windows 为 startup.bat
```

或使用仓库自带脚本（PowerShell，见 `DEPLOY.md`）：

```powershell
$env:CATALINA_HOME = "D:\tomcat9\apache-tomcat-9.0.121-windows-x64\apache-tomcat-9.0.121"
$env:JAVA_HOME     = "D:\JDK\jdk-8"
.\deploy\deploy.ps1 -War target\tea-shop.war
```

首次启动 Tomcat 会解压出 `webapps/tea-shop/`，并在约 10–20 秒内完成 Struts 初始化与 H2 建库。

### 4. 访问

| 入口 | URL |
|---|---|
| 首页（自动跳点单页） | <http://localhost:8080/tea-shop/> |
| 点单页 | <http://localhost:8080/tea-shop/order.action> |
| 登录 / 注册 | <http://localhost:8080/tea-shop/login.action> |
| 管理端入口（登录页切「管理员」页签） | 登录后进入 `/menu.action` |

> 上下文路径为 `/tea-shop`（由 `pom.xml` 的 `finalName` 决定）。部署到独立 Tomcat 时请确保 war 名未被重命名。

### 5. 演示账号

| 身份 | 账号 | 密码 | 来源 |
|---|---|---|---|
| 管理员 | `admin` | `admin123` | `schema.sql` 内置（SHA-256(`tea:` + 明文)） |
| 演示会员 1 | `13800000001`（张三，520 分） | `123456` | `data.sql` |
| 演示会员 2 | `13900000002`（李四，80 分） | `123456` | `data.sql` |

> 会员密码在校验时使用 `SHA-256("tea:" + 明文)`，库中仅存哈希；注册新会员同样只存哈希。

---

## 五、数据库初始化说明

1. **自动初始化（默认）**：`InitListener.contextInitialized()` → `DB.init()`，按顺序执行：
   - `schema.sql`：建 12 张表（`CREATE TABLE IF NOT EXISTS`，可重复执行）+ 补列/回填旧库 + 幂等插入默认管理员 `admin`；
   - `menu.sql`：仅当 `meta.menu != 'v2'` 时执行——先清空菜单相关表并 `ALTER TABLE ... RESTART WITH 1` 重置自增，再导入分类/饮品/规格/库存，最后写 `meta.menu='v2'`；
   - `data.sql`：仅当 `member` 表为空时导入 2 名演示会员与 2 条兑换规则。
2. **数据文件位置**：`jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE` 为相对路径，解析到 **JVM 启动目录**下的 `data/tea-shop.mv.db`（用 `startup.bat` 启动时通常在 `%CATALINA_HOME%\bin\data`；IDE 中启动则在工程根目录）。该目录必须对运行 Tomcat 的用户**可写**，否则启动报 `Database may be already in use` 或建库失败。`data/` 与 `*.mv.db` 已在 `.gitignore` 中忽略，**不会**随仓库分发，每台机器首次启动自动生成。
3. **手工初始化 / 重置**：停 Tomcat → 删除 `data/tea-shop.mv.db`（重置演示数据）→ 重新启动，或执行 `db/init.sql`：
   ```bash
   java -cp "$HOME/.m2/repository/com/h2database/h2/2.2.224/h2-2.2.224.jar" \
        org.h2.tools.RunScript \
        -url "jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE" -user sa -script db/init.sql
   ```
4. **旧库自动升级**：项目迭代中菜单结构变过，`DB.init()` 用 `meta.menu` 版本标记避免旧库与新 `menu.sql` 的 ID 错位；不要手工删 `meta` 表。
5. **数据库账号**：H2 内嵌用户 `sa`、空口令，仅监听本机文件，不存在远程暴露面；如迁至 MySQL 8 请改为独立账号并改 `DB.URL/USER/PASSWORD`（当前为常量，见技术债）。

---

## 六、文档索引

| 文档 | 位置 | 对应课程要求 |
|---|---|---|
| 需求规格说明书 | `docs/需求/需求规格说明书.md` | docs/需求：用例图、用例描述、功能与非功能清单、验收标准 |
| 架构设计说明书 | `docs/设计/架构设计说明书.md` | docs/设计：分层图、模块图、部署图、ADR |
| 数据库设计说明书 | `docs/设计/数据库设计说明书.md` | docs/设计：E-R、表结构、约束与索引 |
| 接口清单 | `docs/设计/接口清单.md` | docs/设计：接口路径、参数、返回与错误码 |
| 测试用例集 | `docs/测试/测试用例集.md` | docs/测试：主要业务路径与异常路径 |
| 数据库脚本 | `db/` | db/：建库脚本与初始化数据脚本 |
| 部署说明 | `DEPLOY.md` | 他机部署与故障定位 |
| AI 协作记录 | `AI_LOG.md` | AI_LOG.md：时间/工具/目的/提示要点/产出/采纳与修改 |
| 实验报告（实验一至八） | 仓库根目录 `实验*.docx` | 过程材料（后续统一移入 `docs/实验报告/`） |

---

## 七、AI 工具使用声明

本项目的 AI 使用遵循课程《设计方案》表 9 的三级规范，并逐条记录在 [`AI_LOG.md`](AI_LOG.md)。

| 项 | 声明内容 |
|---|---|
| 使用的工具 | 通义灵码 2.x（IntelliJ IDEA 2024.1 Ultimate 内）；WorkBuddy（需求/设计文档骨架整理、部署脚本与课程报告排版） |
| L1 自由使用 | 代码补全、API 查询、报错解释、注释、文档措辞润色：在 IDE 内直接使用，未逐条记录，在此声明 |
| L2 须声明 | 需求拆解与用例补全、E-R 与建表草案、架构方案比选、Service 层业务规则与 SQL 生成、重构方案、部署脚本：**全部在 `AI_LOG.md` 逐条记录**（时间、工具、目的、提示要点、产出摘要、采纳与修改） |
| L3 禁止项 | 未整包提交 AI 生成的完整项目；未伪造运行结果或测试记录；未由 AI 代写答辩稿并照读；未隐瞒任何工具使用 |
| 人工把关方式 | 固定基线（JavaEE8 / `javax.*` / Tomcat 9 / JDK 8）后再让 AI 生成；AI 输出经「编译 → 部署 → 页面/接口实测」后才提交；拒绝的 AI 建议在 `AI_LOG.md` 单列并写明原因 |
| 主要未采纳建议 | ① 改用 Spring Boot 3 + Tomcat 10（与 JavaEE8 基线冲突）；② 用 MyBatis/JPA 替代原生 JDBC（引入课程未要求的新依赖，事务边界变隐蔽）；③ 用 Docker Compose 双容器部署（H2 嵌入式无需外部数据库）；④ 依赖前端传价（改为服务端按 `product_spec` 计价） |

---

## 八、已知问题与技术债（答辩前如实说明）

- 会员密码使用固定盐 `tea:` 的前缀拼接 + 单轮 SHA-256，仅满足演示强度；生产应用 BCrypt/Argon2。
- `com.tea.db.DB` 中连接串与账号为常量，尚不支持环境变量/配置文件外置（改进方案见 `docs/设计/架构设计说明书.md` TD-01）。
- 库存扣减与订单写入用同一 JDBC 连接+事务，未接入连接池（H2 文件库单机够用，高并发需 HikariCP + 数据库层隔离）。
- 列表查询未建二级索引（数据量百级），`docs/设计/数据库设计说明书.md` 给出按查询路径应补的索引清单。
- 无自动化单元测试/集成测试，验证以 `docs/测试/测试用例集.md` 手工执行 + 页面截图留痕。
