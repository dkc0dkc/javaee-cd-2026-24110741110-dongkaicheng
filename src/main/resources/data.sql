-- 演示会员与兑换规则（仅 member 表为空时导入；语句幂等，重复执行不产生重复数据）。
-- 本文件为会员/兑换规则数据的唯一权威源；db/seed.sql 中的对应段为本文件离线镜像，
-- 二者互斥使用（DB.init 读本文件，离线建库读 db/init.sql），且均幂等，避免重复插入。

INSERT INTO member(name, phone, points, password) SELECT '张三','13800000001',520,'5ab7dbc1a1509f4f7b7799ff15b9b080be628ef488c063f716cbc97aec4f6073' WHERE NOT EXISTS (SELECT 1 FROM member WHERE phone='13800000001');
INSERT INTO member(name, phone, points, password) SELECT '李四','13900000002',80,'5ab7dbc1a1509f4f7b7799ff15b9b080be628ef488c063f716cbc97aec4f6073' WHERE NOT EXISTS (SELECT 1 FROM member WHERE phone='13900000002');

INSERT INTO redeem_rule(name, points, discount) SELECT '5元抵扣券', 200, 5.00 WHERE NOT EXISTS (SELECT 1 FROM redeem_rule WHERE name='5元抵扣券' AND points=200);
INSERT INTO redeem_rule(name, points, discount) SELECT '15元抵扣券', 500, 15.00 WHERE NOT EXISTS (SELECT 1 FROM redeem_rule WHERE name='15元抵扣券' AND points=500);
