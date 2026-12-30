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
