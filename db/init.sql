-- ============================================================================
-- 茶语时光 · 奶茶店点单与会员积分系统 · 一键建库脚本（H2 2.2.224）
--
-- 用法（在仓库根目录执行；Windows CMD 用 ^ 续行，Linux/macOS 用 \ 续行）：
--   java -cp %USERPROFILE%\.m2\repository\com\h2database\h2\2.2.224\h2-2.2.224.jar ^
--        org.h2.tools.RunScript ^
--        -url "jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE" ^
--        -user sa -script db/init.sql
--
-- 说明：
--   1) 本文件 = db/schema.sql（表结构，幂等）+ db/seed.sql（演示数据，幂等可重复执行）。
--   2) 正常启动应用时无需手工执行：InitListener → DB.init() 会自动按
--      schema.sql → menu.sql（版本标记 meta.menu=v2）→ data.sql（member 为空）顺序初始化。
--      本脚本用于「数据目录只读/由运维预置」「H2 Console 检查表结构」「迁移 MySQL 参考」。
--   3) 脚本 SQL 为 H2 语法；迁移到 MySQL 8 时需去掉 IF NOT EXISTS 的 ALTER 写法与
--      MERGE ... KEY(k)（详见 docs/设计/数据库设计说明书.md 第 7 节）。
-- ============================================================================

-- ============================ 一、表结构（幂等） ============================
-- ============================================================================
-- 茶语时光 · 奶茶店点单与会员积分系统 · 数据库建库脚本（表结构）
--
-- 目标数据库：H2 2.2.224（文件模式，jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE）
-- 来源与一致性：本文件与 src/main/resources/schema.sql 内容一致；应用每次启动时
--   由 InitListener 调用 DB.init() 自动执行该脚本（全部语句幂等，可重复执行）。
--
-- 一键初始化请直接用 db/init.sql；手工分步执行见下：
--   java -cp %USERPROFILE%\.m2\repository\com\h2database\h2\2.2.224\h2-2.2.224.jar ^
--        org.h2.tools.RunScript ^
--        -url "jdbc:h2:file:./data/tea-shop;AUTO_SERVER=TRUE" ^
--        -user sa -script db/init.sql
-- ============================================================================

-- 奶茶店点单与会员积分系统 表结构（H2，兼容 MySQL 语法风格）

CREATE TABLE IF NOT EXISTS category (
    id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS product (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    category_id BIGINT NOT NULL,
    name        VARCHAR(100) NOT NULL,
    remark      VARCHAR(200),
    on_sale     BOOLEAN NOT NULL DEFAULT TRUE
);

-- 饮品图片（相对 /img 的文件名）。兼容旧库：启动时补列并按名称映射演示图片。
ALTER TABLE product ADD COLUMN IF NOT EXISTS image VARCHAR(100);
UPDATE product SET image='pearl-milk-tea.png'     WHERE name='珍珠奶茶' AND (image IS NULL OR image='');
UPDATE product SET image='coconut-milk-tea.png'   WHERE name='椰果奶茶' AND (image IS NULL OR image='');
UPDATE product SET image='mango-green-tea.png'    WHERE name='芒果绿茶' AND (image IS NULL OR image='');
UPDATE product SET image='lemon-black-tea.png'    WHERE name='柠檬红茶' AND (image IS NULL OR image='');
UPDATE product SET image='americano.png'          WHERE name='美式咖啡' AND (image IS NULL OR image='');

-- 订单评价：每笔已完成订单可评价一次。
CREATE TABLE IF NOT EXISTS review (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id    BIGINT NOT NULL,
    member_id   BIGINT NOT NULL,
    rating      INT NOT NULL DEFAULT 5,
    content     VARCHAR(500),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 管理员账号（管理端登录用）
CREATE TABLE IF NOT EXISTS admin_user (
    id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL
);

-- 默认管理员 admin / admin123（SHA-256 加盐，幂等：不存在才插入）
INSERT INTO admin_user(username, password)
SELECT 'admin', 'a238d2f5881356ead79d622ac396524bed36a6d727a1cae1e64af72eef00578d'
 WHERE NOT EXISTS (SELECT 1 FROM admin_user WHERE username='admin');

-- 种子数据版本标记（用于旧库自动升级演示菜单，导入后由 DB.init 写入）
CREATE TABLE IF NOT EXISTS meta (
    k VARCHAR(50) PRIMARY KEY,
    v VARCHAR(100)
);

-- 饮品规格（中杯/大杯…），价格挂在规格上
CREATE TABLE IF NOT EXISTS product_spec (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL,
    spec_name  VARCHAR(50) NOT NULL,
    price      DECIMAL(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS member (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL,
    phone      VARCHAR(20) NOT NULL UNIQUE,
    points     INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 会员登录密码（SHA-256 加盐哈希，格式 tea:明文）。
-- 兼容旧库：每次启动自动补列，并把未设置密码的会员重置为演示密码 123456。
ALTER TABLE member ADD COLUMN IF NOT EXISTS password VARCHAR(100);
UPDATE member SET password='5ab7dbc1a1509f4f7b7799ff15b9b080be628ef488c063f716cbc97aec4f6073'
 WHERE password IS NULL OR password='';

CREATE TABLE IF NOT EXISTS orders (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_no   VARCHAR(32) NOT NULL UNIQUE,
    member_id  BIGINT,
    amount     DECIMAL(10,2) NOT NULL,
    pay_amount DECIMAL(10,2),
    status     VARCHAR(20) NOT NULL DEFAULT 'CREATED',  -- CREATED 待支付 / PAID 已支付 / COMPLETED 已完成 / CANCELLED 已取消
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    paid_at    TIMESTAMP
);

CREATE TABLE IF NOT EXISTS order_item (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id     BIGINT NOT NULL,
    product_id   BIGINT NOT NULL,
    product_name VARCHAR(100),
    spec_name    VARCHAR(50),
    price        DECIMAL(10,2) NOT NULL,
    quantity     INT NOT NULL,
    subtotal     DECIMAL(10,2) NOT NULL
);

-- 库存：product_id 为空表示通用原料（杯子、吸管等），否则绑定某款饮品
CREATE TABLE IF NOT EXISTS stock (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT,
    name       VARCHAR(100) NOT NULL,
    unit       VARCHAR(20) NOT NULL DEFAULT '份',
    quantity   INT NOT NULL DEFAULT 0,
    threshold  INT NOT NULL DEFAULT 10
);

-- 积分流水：EARN 累计 / REDEEM 兑换（负数）
CREATE TABLE IF NOT EXISTS point_log (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    member_id  BIGINT NOT NULL,
    order_id   BIGINT,
    log_type   VARCHAR(10) NOT NULL,
    points     INT NOT NULL,
    remark     VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 积分兑换规则：N 积分换 M 元抵扣
CREATE TABLE IF NOT EXISTS redeem_rule (
    id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    points   INT NOT NULL,
    discount DECIMAL(10,2) NOT NULL,
    active   BOOLEAN NOT NULL DEFAULT TRUE
);


-- ============================ 二、演示数据（幂等，可重复执行） ============================
-- ============================================================================
-- 茶语时光 · 奶茶店点单与会员积分系统 · 初始化数据脚本（菜单 + 演示会员 + 兑换规则）
--
-- 说明：本文件 = src/main/resources/menu.sql + src/main/resources/data.sql 的合并版。
--   menu.sql  首次启动（meta.k='menu' 不为 v2）时由 DB.init() 执行：
--             4 个分类 / 14 款饮品 / 27 条规格 / 20 条库存原料
--   data.sql  member 表为空时由 DB.init() 执行：
--             2 名演示会员（初始积分 520 / 80）、2 条积分兑换规则
-- 注意：本脚本全部为幂等写入（菜单段「表空才导入」、会员/规则段 NOT EXISTS），
--   重复执行不会产生重复数据；会员/规则与唯一权威源 src/main/resources/data.sql 同源，
--   DB.init() 运行时只读 menu.sql+data.sql、离线建库只读 db/init.sql，二者互斥使用。
--   需重置演示数据时，先删除 H2 数据文件（data/tea-shop.mv.db）再执行 db/init.sql。
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. 演示菜单：分类 / 饮品 / 规格 / 库存
-- ---------------------------------------------------------------------------
-- 演示菜单（分类 / 饮品 / 规格 / 库存）。
-- 空库或检测到旧版菜单时由 DB.init 自动导入，用于旧库升级。

INSERT INTO category(name) SELECT * FROM (VALUES ('经典奶茶'),('水果茶'),('咖啡'),('轻乳茶')) AS v(name) WHERE (SELECT COUNT(*) FROM category)=0;

INSERT INTO product(category_id,name,remark,image) SELECT * FROM (VALUES (1,'珍珠奶茶','招牌','pearl-milk-tea.png'),
 (1,'椰果奶茶',NULL,'coconut-milk-tea.png'),
 (1,'黑糖珍珠鲜奶','冬季热卖','brown-sugar-pearl.png'),
 (1,'芋泥啵啵奶茶','人气推荐','taro-boba.png'),
 (2,'芒果绿茶','季节限定','mango-green-tea.png'),
 (2,'柠檬红茶',NULL,'lemon-black-tea.png'),
 (2,'杨枝甘露','经典港式','mango-pomelo.png'),
 (2,'满杯葡萄','当季鲜果','grape-tea.png'),
 (2,'西瓜啵啵','清爽解暑','watermelon.png'),
 (3,'美式咖啡',NULL,'americano.png'),
 (3,'生椰拿铁','丝滑香浓','coconut-latte.png'),
 (3,'抹茶拿铁','抹茶控必点','matcha-latte.png'),
 (4,'桂花乌龙','淡雅清香','osmanthus-oolong.png'),
 (4,'茉莉奶绿','清新奶香','jasmine-milk-tea.png')) AS v(category_id,name,remark,image) WHERE (SELECT COUNT(*) FROM product)=0;

INSERT INTO product_spec(product_id,spec_name,price) SELECT * FROM (VALUES (1,'中杯',12.00),(1,'大杯',15.00),
 (2,'中杯',11.00),(2,'大杯',14.00),
 (3,'中杯',13.00),(3,'大杯',16.00),
 (4,'中杯',14.00),(4,'大杯',17.00),
 (5,'标准',10.00),(5,'大杯',13.00),
 (6,'标准',8.00),(6,'大杯',11.00),
 (7,'标准',15.00),(7,'大杯',18.00),
 (8,'标准',14.00),(8,'大杯',17.00),
 (9,'标准',12.00),(9,'大杯',15.00),
 (10,'标准',9.00),
 (11,'标准',16.00),(11,'大杯',19.00),
 (12,'标准',15.00),(12,'大杯',18.00),
 (13,'标准',10.00),(13,'大杯',13.00),
 (14,'标准',11.00),(14,'大杯',14.00)) AS v(product_id,spec_name,price) WHERE (SELECT COUNT(*) FROM product_spec)=0;

-- 每款饮品绑定原料库存：每卖 1 杯，各扣 1 份
INSERT INTO stock(product_id,name,unit,quantity,threshold) SELECT * FROM (VALUES (1,'珍珠奶茶-茶底','杯',50,10),(1,'珍珠','份',80,15),
 (2,'椰果奶茶-茶底','杯',40,10),(2,'椰果','份',60,15),
 (3,'黑糖珍珠鲜奶-茶底','杯',35,8),(3,'黑糖珍珠','份',55,12),
 (4,'芋泥啵啵奶茶-茶底','杯',30,8),(4,'芋泥','份',40,10),
 (5,'芒果绿茶-茶底','杯',30,8),(5,'芒果浆','份',35,10),
 (6,'柠檬红茶-茶底','杯',45,8),(6,'柠檬','个',50,10),
 (7,'杨枝甘露-茶底','杯',25,6),
 (8,'满杯葡萄-茶底','杯',25,6),
 (9,'西瓜啵啵-茶底','杯',25,6),
 (10,'美式咖啡-咖啡豆','份',25,8),
 (11,'生椰拿铁-咖啡豆','份',20,6),
 (12,'抹茶拿铁-抹茶粉','份',20,6)) AS v(product_id,name,unit,quantity,threshold) WHERE (SELECT COUNT(*) FROM stock)=0;

-- 通用原料（product_id 为空，需手工扣减管理）
INSERT INTO stock(product_id,name,unit,quantity,threshold) SELECT * FROM (VALUES (NULL,'一次性杯子','个',200,50),
 (NULL,'吸管','根',300,50)) AS v(product_id,name,unit,quantity,threshold) WHERE (SELECT COUNT(*) FROM stock)=0;

-- ---------------------------------------------------------------------------
-- 2. 演示会员与积分兑换规则
-- ---------------------------------------------------------------------------
-- 演示会员与兑换规则（仅 member 表为空时导入）。
-- 会员登录密码均为 123456（SHA-256 加盐哈希）

INSERT INTO member(name, phone, points, password) SELECT '张三','13800000001',520,'5ab7dbc1a1509f4f7b7799ff15b9b080be628ef488c063f716cbc97aec4f6073' WHERE NOT EXISTS (SELECT 1 FROM member WHERE phone='13800000001');
INSERT INTO member(name, phone, points, password) SELECT '李四','13900000002',80,'5ab7dbc1a1509f4f7b7799ff15b9b080be628ef488c063f716cbc97aec4f6073' WHERE NOT EXISTS (SELECT 1 FROM member WHERE phone='13900000002');

INSERT INTO redeem_rule(name, points, discount) SELECT '5元抵扣券', 200, 5.00 WHERE NOT EXISTS (SELECT 1 FROM redeem_rule WHERE name='5元抵扣券' AND points=200);
INSERT INTO redeem_rule(name, points, discount) SELECT '15元抵扣券', 500, 15.00 WHERE NOT EXISTS (SELECT 1 FROM redeem_rule WHERE name='15元抵扣券' AND points=500);
