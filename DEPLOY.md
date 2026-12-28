# DEPLOY.md — 部署与复现说明

> 项目：茶语时光 · 奶茶店点单与会员积分系统（`dkc0dkc/struts-dkc`）  
> 目标：**没有参与开发的人**，按本文可在自己的机器上把系统跑起来并走通主流程。  
> 技术基线：Java EE 8（`javax.*`）+ JDK 8 + Maven 3.8+ + **Tomcat 9** + H2 2.2.224（内嵌，免安装）

---

## 0. 部署前自检（5 项，全部满足再往下）

| # | 检查项 | 命令 | 期望 |
|---|---|---|---|
| 1 | JDK 为 8 | `java -version` | `1.8.0_xxx`（≥ 8，**不要用 11+ 的 jakarta 环境混用**） |
| 2 | Maven 可用 | `mvn -v` | `Apache Maven 3.8+`，且 `Java version: 1.8` |
| 3 | Tomcat 为 **9.x** | `%CATALINA_HOME%\bin\version.bat`（Linux：`version.sh`） | `Apache Tomcat/9.0.x`（**10.x 会因 `javax`→`jakarta` 报 ClassNotFoundException**） |
| 4 | 8080 未被占用 | `netstat -ano \| findstr :8080`（Linux：`ss -lntp \| grep 8080`） | 无输出，或结束占用进程 |
| 5 | `JAVA_HOME` 指向 JDK 8 | `echo %JAVA_HOME%` | 有效路径，`%JAVA_HOME%\bin\java.exe` 存在 |

> 若 Tomcat 启动脚本找不到 Java：显式设置 `JAVA_HOME` 后再启动，例如  
> `set JAVA_HOME=D:\JDK\jdk-8`（CMD）或 `$env:JAVA_HOME='D:\JDK\jdk-8'`（PowerShell）。

---

## 1. 获取代码并构建

```bash
git clone https://github.com/dkc0dkc/struts-dkc.git
cd struts-dkc
mvn -B clean package -DskipTests
```

期望输出：`BUILD SUCCESS`，产物 `target/tea-shop.war`（约 31 MB，含 16 张饮品图）。  
上下文路径固定为 **`/tea-shop`**（`pom.xml` 中 `<finalName>tea-shop</finalName>`），**请勿重命名 war**。

---

## 2. 部署到 Tomcat 9

### 方式 A：一键脚本（Windows PowerShell 5.1 / 7，推荐）

```powershell
$env:JAVA_HOME     = "D:\JDK\jdk-8"
$env:CATALINA_HOME = "D:\tomcat9\apache-tomcat-9.0.121-windows-x64\apache-tomcat-9.0.121"
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
.\deploy\deploy.ps1 -War .\target\tea-shop.war
```

脚本动作：校验 war → `shutdown.bat` 停旧实例 → 删除 `webapps/tea-shop/` 旧解压目录 → 复制 war → `startup.bat` → 轮询 `http://localhost:8080/tea-shop/order.action` 直到 HTTP 200。

### 方式 B：手工部署

```bash
# 1) 停 Tomcat
"%CATALINA_HOME%\bin\shutdown.bat"          # Linux: shutdown.sh
# 2)（可选）清掉旧解压目录，避免热部署缓存不一致
rmdir /S /Q "%CATALINA_HOME%\webapps\tea-shop"
# 3) 投放 war
copy target\tea-shop.war "%CATALINA_HOME%\webapps\"
# 4) 启动
"%CATALINA_HOME%\bin\startup.bat"           # Linux: startup.sh
```

> 若 Tomcat 安装目录带空格或中文，`startup.bat` 可能因引号处理失败，优先使用不含空格/中文的路径（例：`D:\tomcat9\...`）。

---

## 3. 验证部署成功

1. **解压检查**：`%CATALINA_HOME%\webapps\tea-shop\` 应出现 `WEB-INF/classes`、`WEB-INF/lib`、`index.jsp`、`order.action` 所需资源与 `img/`。
2. **日志检查**：`%CATALINA_HOME%\logs\catalina.*.log` 出现 `Deployment of web application archive ... tea-shop.war has finished`；`localhost.*.log` 无 `ClassNotFoundException` / `NoSuchMethodError`。
3. **HTTP 检查**：
   - 浏览器打开 <http://localhost:8080/tea-shop/> → 自动跳转到 `order.action`，看到左侧分类（经典奶茶 / 水果茶 / 咖啡 / 轻乳茶）与 14 款饮品图片。
   - 打开 <http://localhost:8080/tea-shop/login.action> → 出现用户 / 管理员两个页签。
4. **业务冒烟**：点单页选「珍珠奶茶-中杯」×1 → 去结算 → 支付页 → 填任意手机号/下单（游客可下单），或登录演示会员 `13800000001 / 123456` 后下单并在「我的订单」看到订单。
5. **管理端冒烟**：`login.action` 切「管理员」页签，用 `admin / admin123` 登录 → 进入菜单管理 → 订单管理 → 会员积分 → 库存管理四个页面均可打开。

---

## 4. 数据库初始化

- **默认无需手工操作**：`InitListener` 在应用启动时调用 `DB.init()`，自动执行 `schema.sql` → `menu.sql`（`meta.menu` 版本不符或空库时）→ `data.sql`（`member` 为空时）。
- **数据文件位置**：`jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE`，相对 **JVM 启动目录**。用 `startup.bat` 启动时通常落在 `%CATALINA_HOME%\bin\data\tea-shop.mv.db`；在 IDE 中启动则落在工程根目录 `data/`。该目录必须可写。
- **重置演示数据**：停 Tomcat → 删除 `data/tea-shop.mv.db` → 重启。
- **手工/预置建库**（可选）：
  ```bash
  java -cp "%USERPROFILE%\.m2\repository\com\h2database\h2\2.2.224\h2-2.2.224.jar" ^
       org.h2.tools.RunScript ^
       -url "jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE" -user sa -script db/init.sql
  ```
- 脚本口径：`db/init.sql` = `db/schema.sql`（表结构，幂等）+ `db/seed.sql`（演示数据，一次性），详见 `db/` 与 `docs/设计/数据库设计说明书.md`。

---

## 5. 演示账号

| 身份 | 账号 | 密码 | 说明 |
|---|---|---|---|
| 管理员 | `admin` | `admin123` | 登录页「管理员」页签；可进菜单/订单/会员/库存管理 |
| 会员（张三） | `13800000001` | `123456` | 初始 520 分（金卡） |
| 会员（李四） | `13900000002` | `123456` | 初始 80 分（普通会员） |

口令以 `SHA-256("tea:" + 明文)` 存库（`MemberService.hash`），库中无明文。

---

## 6. 常见故障分支（按现象定位）

| 现象 | 可能原因 | 定位命令 / 检查点 | 处置 |
|---|---|---|---|
| 启动即退出，`logs` 无新内容 | `JAVA_HOME` 未设置或指向 JRE；`CATALINA_HOME` 不对 | 直接运行 `%CATALINA_HOME%\bin\catalina.bat run` 看控制台报错 | 设置 `JAVA_HOME` 到 JDK 8；确认 `CATALINA_HOME` 是含 `bin/conf/webapps` 的那层目录 |
| 8080 已被占用 | 上次 Tomcat 未停干净 | `netstat -ano \| findstr :8080` + `tasklist /FI "PID eq <PID>"` | `shutdown.bat` 或 `taskkill /PID <PID> /F` 后重启 |
| 访问 `/tea-shop/` 返回 **404** | war 未解压 / war 被改名 / 上下文不是 `tea-shop` | 看 `webapps/` 是否有 `tea-shop.war`；看 `logs/catalina.*.log` 是否 `Deployment ... finished`；确认访问的是 `/tea-shop/order.action` | 保持 `finalName=tea-shop`，重新投放 war；删除旧 `webapps/tea-shop` 后重启 |
| 页面报 `ClassNotFoundException: javax.servlet.*` 或 `jakarta.servlet.*` | 用了 Tomcat 10+；或 war 中打入了 servlet-api | 看 `version.bat` 主版本；`unzip -l target/tea-shop.war \| findstr servlet` 应无 servlet-api jar | 换 Tomcat 9；pom 中 servlet-api 必须 `provided` |
| 启动日志出现 `Database may be already in use` / `Database not found` / 建库失败 | `data/` 目录不可写；另一个进程占用同一 H2 文件（`AUTO_SERVER` 也需文件锁）；相对路径解析到无权限目录 | 看异常里 `jdbc:h2:file:` 后面的实际路径；确认运行用户对其父目录有写权限 | 关闭占用进程；把 Tomcat 装到可写路径（不要放 `Program Files`）；或把数据目录显式改到可写位置后重启 |
| 登录报 “手机号或密码错误” | 账号不是演示数据 / 首次启动 `data.sql` 未导入 | 用 `admin/admin123` 或 `13800000001/123456`；删除 `data/tea-shop.mv.db` 让启动重建 | 核对是否连到了旧数据文件（见上一条路径） |
| 菜单/点单页无图片、布局错乱 | 资源按 `/img/...` 绝对路径请求导致上下文丢失 | 浏览器 F12 → Network 看 404 路径是否缺少 `/tea-shop/` 前缀 | 本项目 JSP 已统一使用 `${pageContext.request.contextPath}`；若二次开发请保持 |
| 部署后改了 JSP 不生效 | Tomcat 解压目录残留旧编译 | 看 `webapps/tea-shop/WEB-INF/classes` 与 `work/` 时间戳 | 删除 `webapps/tea-shop` 与 `work/Catalina/localhost/tea-shop` 后重新投放 war |
| 构建失败：`mvn` 拉不到依赖 | 离线 / 仓库被墙 | 看 `mvn -X` 首个 `Could not transfer` | 配置阿里云 Maven 镜像后 `mvn -U clean package` |

---

## 7. 快速回滚

1. `shutdown.bat` 停 Tomcat；
2. 删除 `webapps/tea-shop/` 与 `webapps/tea-shop.war`（或换回上一版 war）；
3. 删除 `work/Catalina/localhost/tea-shop/` 缓存；
4. `startup.bat` 重启，按第 3 节验证。

数据在 `data/tea-shop.mv.db`，备份/回滚只需复制该文件（停服后复制）。
