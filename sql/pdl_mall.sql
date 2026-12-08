-- =============================================================
--  秦小建严选 · 胖东来式电商（JavaWeb 课程作业）
--  数据库：pdl_mall   字符集：utf8mb4
--  导入方式：mysql -u root -p --default-character-set=utf8mb4 < pdl_mall.sql
-- =============================================================
DROP DATABASE IF EXISTS pdl_mall;
CREATE DATABASE pdl_mall DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE pdl_mall;

-- -------------------------------------------------------------
-- 1. 后台管理员
-- -------------------------------------------------------------
CREATE TABLE admin (
  id          INT PRIMARY KEY AUTO_INCREMENT,
  username    VARCHAR(32)  NOT NULL UNIQUE COMMENT '登录账号',
  password    VARCHAR(64)  NOT NULL        COMMENT '登录密码（课程演示用明文）',
  real_name   VARCHAR(32)                  COMMENT '姓名',
  created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='后台管理员';

INSERT INTO admin (username, password, real_name) VALUES
('admin', '123456', '秦建业'),
('pdl',   '888888', '胖东来店长');

-- -------------------------------------------------------------
-- 2. 商品
-- -------------------------------------------------------------
CREATE TABLE product (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  name         VARCHAR(100)  NOT NULL                    COMMENT '商品名称',
  subtitle     VARCHAR(200)                              COMMENT '一句话卖点',
  category     VARCHAR(32)   NOT NULL                    COMMENT '分类编码',
  price        DECIMAL(10,2) NOT NULL                    COMMENT '售价',
  origin_price DECIMAL(10,2)                             COMMENT '原价（划线价）',
  stock        INT           NOT NULL DEFAULT 0          COMMENT '库存',
  sales        INT           NOT NULL DEFAULT 0          COMMENT '销量',
  image        VARCHAR(200)                              COMMENT '图片文件名',
  badge        VARCHAR(20)                               COMMENT '角标：新品/限时/爆款',
  description  TEXT                                      COMMENT '详情描述',
  status       TINYINT       NOT NULL DEFAULT 1          COMMENT '1=上架 0=下架',
  created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_category (category),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- -------------------------------------------------------------
-- 3. 订单（主表 + 明细）
-- -------------------------------------------------------------
CREATE TABLE orders (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  order_no   VARCHAR(32) NOT NULL UNIQUE,
  receiver   VARCHAR(32) NOT NULL,
  phone      VARCHAR(20),
  address    VARCHAR(200),
  total      DECIMAL(10,2) NOT NULL,
  status     VARCHAR(16) DEFAULT '待发货',
  remark     VARCHAR(200),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单主表';

CREATE TABLE order_item (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  order_id     INT NOT NULL,
  product_id   INT,
  product_name VARCHAR(100),
  image        VARCHAR(200),
  price        DECIMAL(10,2),
  qty          INT NOT NULL,
  CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单明细';

-- -------------------------------------------------------------
-- 4. 库存流水（作业4：入库/出库记录）
-- -------------------------------------------------------------
CREATE TABLE stock_log (
  id          INT PRIMARY KEY AUTO_INCREMENT,
  product_id  INT NOT NULL,
  product_name VARCHAR(100),
  type        VARCHAR(8)  NOT NULL COMMENT 'in=入库 out=出库',
  change_qty  INT NOT NULL,
  before_qty  INT,
  after_qty   INT,
  operator    VARCHAR(32),
  remark      VARCHAR(200),
  created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存流水';

-- -------------------------------------------------------------
-- 5. 商品种子数据（25 件）
-- -------------------------------------------------------------
INSERT INTO product (name, subtitle, category, price, origin_price, stock, sales, image, badge, description, status) VALUES
-- 玩偶周边
('大胖毛绒玩偶 39cm', '软糯亲肤，抱起来就不想撒手', 'plush', 99.00, 139.00, 120, 3862, 'p01-dapang.svg', '胖东来同款', '三胖家族大哥大胖，39cm 高，A 类短绒面料，内填高回弹 PP 棉。憨厚脸型 + 标志性小眼睛，是店内被抱得最多的一只。', 1),
('小胖毛绒挂件 12cm', '书包、钥匙、工牌都能挂', 'plush', 29.90, 39.90, 486, 9215, 'p02-xiaopang.svg', '人气', '三胖家族最活泼的小胖，12cm 挂件尺寸，附金属挂扣。机洗不掉毛，被摸得越久越软。', 1),
('三胖抱枕 45cm', '午休神器，办公室抢手货', 'plush', 79.00, 99.00, 203, 2871, 'p03-sanpang.svg', NULL, '45×45cm 方形抱枕，正面三胖大脸，背面纯色。内芯可拆洗，填充饱满不塌。', 1),
('三胖帆布包', '能装下两台笔记本的帆布袋', 'plush', 49.00, 69.00, 0, 4102, 'p04-bag.svg', '新品', '12 安加厚帆布，容量 18L，可装 16 寸笔记本 + 一堆杂物。内置小口袋，肩带加宽不勒肩。', 1),
('胖东来同款购物袋', '结实到能拎两箱牛奶', 'plush', 19.90, 29.90, 640, 15230, 'p05-tote.svg', '爆款', '加厚 PP 编织，承重 15kg，可折叠成巴掌大。门店同款配色，买菜拎货都不怕。', 1),
('三胖盲盒手办', '6 款随机，隐藏款是金箔三胖', 'plush', 59.00, 69.00, 88, 1140, 'p06-blindbox.svg', '限量', 'PVC 材质 8cm 手办，共 6 个常规款 + 1 个隐藏款。拆盒前谁也不知道会遇见哪只三胖。', 1),
-- 河南特产
('道口烧鸡礼盒 800g', '百年老字号，真空锁鲜', 'specialty', 128.00, 158.00, 56, 964, 'p07-chicken.svg', '河南老字号', '滑县道口镇传统工艺，八味调料老汤卤制，肉烂脱骨。真空整只装，礼盒含两只。', 1),
('原阳大米 5kg', '黄河水灌溉，颗粒饱满', 'specialty', 59.90, 69.90, 140, 2233, 'p08-rice.svg', NULL, '原阳黄金晴品种，黄河水灌溉，米粒晶莹，蒸出来油亮回甘。真空砖包装，5kg 家庭装。', 1),
('辉县山楂条 500g', '太行山下的酸甜', 'specialty', 25.90, 32.00, 310, 1580, 'p09-hawthorn.svg', NULL, '辉县太行山山楂，低温烘干制成条，酸甜不齁，无添加色素。办公室解腻小零食。', 1),
('信阳毛尖 100g', '明前嫩芽，栗香回甘', 'specialty', 168.00, 228.00, 40, 612, 'p10-tea.svg', '明前', '信阳浉河港核心产区，明前一芽一叶，手工炒制。栗香明显，三泡仍有余味。', 1),
('逍遥镇胡辣汤料', '在家复刻一碗地道河南味', 'specialty', 39.90, 49.90, 220, 3410, 'p11-hulatang.svg', '爆款', '逍遥镇配方，含胡辣汤底料 + 面筋包 + 牛肉粒。10 分钟煮出一锅，冬天早上来一碗。', 1),
('开封花生糕 300g', '入口即化，老开封点心', 'specialty', 22.80, 28.00, 175, 1870, 'p12-peanut.svg', NULL, '开封百年糕点铺手艺，花生仁 + 麦芽糖手工压制，层层起酥，甜而不腻。', 1),
('焦作铁棍山药 2.5kg', '粉糯拉丝，煲汤一绝', 'specialty', 45.00, 55.00, 95, 1432, 'p13-yam.svg', NULL, '温县铁棍山药，条形顺直，断面雪白拉丝。蒸、炖、煲汤都合适，冬季养生必备。', 1),
-- 生鲜熟食
('现烤大列巴', '每天 10:00 出炉，限量 200 个', 'fresh', 18.80, 22.00, 64, 5720, 'p14-bread.svg', '当日现烤', '门店现烤，外皮微硬内里绵软，麦香浓郁。无添加防腐剂，当天吃完最佳。', 1),
('卤味拼盘 500g', '鸭脖、翅尖、豆干、藕片', 'fresh', 39.80, 49.80, 0, 2180, 'p15-braise.svg', NULL, '当日现卤，麻辣与五香双拼。真空装，开袋即食，追剧下酒都合适。', 1),
('阳光玫瑰葡萄 1kg', '脆甜无籽，一串能吃完', 'fresh', 49.90, 69.90, 38, 1120, 'p16-grape.svg', '限时', '云南产地直发，果粒饱满，脆甜爆汁，无籽。冷链配送，到货冰袋还在。', 1),
('鲜牛奶 950ml', '巴氏杀菌，当天到店', 'fresh', 15.90, 19.90, 210, 6820, 'p17-milk.svg', NULL, '本地牧场巴氏杀菌鲜牛奶，蛋白质 3.3g/100ml。冷藏保存，开封 24 小时内喝完。', 1),
-- 家居日用
('竹纤维洗碗手套', '不伤手，冬天不冻手', 'home', 12.90, 16.90, 420, 2610, 'p18-gloves.svg', NULL, '内衬竹纤维绒毛，外層防滑颗粒，耐高温 80℃。洗碗、擦灶台都好用。', 1),
('洗衣凝珠 30颗', '一颗搞定一桶衣服', 'home', 39.90, 59.90, 260, 4480, 'p19-detergent.svg', '爆款', '深层洁净配方，遇水即溶，留香 72 小时。30 颗装，机洗手洗都能用。', 1),
('纯棉毛巾两条装', 'A 类婴幼儿标准', 'home', 19.90, 29.90, 380, 3320, 'p20-towel.svg', NULL, '32 支长绒棉，A 类标准，吸水快干不掉毛。每条 70×34cm，两条装。', 1),
-- 美妆个护
('尿素护手霜 60g', '干裂手救星，秋冬必备', 'beauty', 29.90, 39.90, 300, 2980, 'p21-handcream.svg', NULL, '10% 尿素 + 凡士林，深层滋润不黏腻。洗手后随手涂，一周改善倒刺。', 1),
('山茶花香皂 100g', '冷制手工皂，洗完不紧绷', 'beauty', 9.90, 15.90, 520, 5140, 'p22-soap.svg', NULL, '冷制工艺保留甘油，山茶花精油调香，泡沫细腻。洗脸洗手都温和。', 1),
-- 零食饮料
('卫龙大面筋 106g', '国民辣条，童年的味道', 'snack', 5.90, 7.90, 800, 18240, 'p23-latiao.svg', NULL, '经典麻辣味，独立小包装，办公室抽屉常备。', 1),
('海盐苏打饼干 400g', '低糖解馋，配茶刚好', 'snack', 12.80, 16.80, 360, 2210, 'p24-biscuit.svg', NULL, '海盐 + 小麦粉，酥脆不油。独立小包 20 袋，办公室下午茶。', 1),
('冰镇酸梅汤 1L', '熬出来的，不是冲的', 'snack', 6.90, 9.90, 150, 3960, 'p25-drink.svg', '冰镇', '乌梅、山楂、陈皮慢熬 4 小时，冰镇后饮用。无香精，冷藏保存。', 1);

-- -------------------------------------------------------------
-- 6. 演示订单（作业3/4 后台可见）
-- -------------------------------------------------------------
INSERT INTO orders (order_no, receiver, phone, address, total, status, remark, created_at) VALUES
('PDL20261114001', '李雨桐', '13800001234', '河南省新乡市红旗区华兰大道 369 号 3 号楼 502', 158.90, '已发货', '麻烦放门口快递柜', DATE_SUB(NOW(), INTERVAL 2 DAY)),
('PDL20261114002', '张一鸣', '13900005678', '河南省郑州市金水区花园路 88 号', 217.80, '待发货', NULL, DATE_SUB(NOW(), INTERVAL 1 DAY));

INSERT INTO order_item (order_id, product_id, product_name, image, price, qty) VALUES
(1, 7, '道口烧鸡礼盒 800g', 'p07-chicken.svg', 128.00, 1),
(1, 23, '卫龙大面筋 106g', 'p23-latiao.svg', 5.90, 2),
(1, 25, '冰镇酸梅汤 1L', 'p25-drink.svg', 6.90, 2),
(2, 10, '信阳毛尖 100g', 'p10-tea.svg', 168.00, 1),
(2, 14, '现烤大列巴', 'p14-bread.svg', 18.80, 1),
(2, 24, '海盐苏打饼干 400g', 'p24-biscuit.svg', 12.80, 1);

-- -------------------------------------------------------------
-- 7. 演示库存流水
-- -------------------------------------------------------------
INSERT INTO stock_log (product_id, product_name, type, change_qty, before_qty, after_qty, operator, remark) VALUES
(1, '大胖毛绒玩偶 39cm', 'in', 100, 20, 120, 'admin', '双十一补货'),
(2, '小胖毛绒挂件 12cm', 'in', 300, 186, 486, 'admin', '新品到仓'),
(4, '三胖帆布包', 'out', 50, 50, 0, 'admin', '售罄，等待补货');

SELECT '数据库初始化完成' AS msg,
       (SELECT COUNT(*) FROM product) AS 商品数,
       (SELECT COUNT(*) FROM orders)  AS 订单数;
