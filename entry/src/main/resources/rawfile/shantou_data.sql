-- ============================================
-- 汕头旅游APP 种子数据文件
-- Shantou Travel App Seed Data SQL
-- 版本: 1.0
-- 说明: 首次启动时自动执行，初始化所有业务数据
-- ============================================

-- ============================================
-- 1. 景点数据 (scenic_spots)
-- ============================================
INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(1, '小公园开埠区', '历史文化', '金平区', '汕头老城区核心，保留着中国最大的骑楼建筑群', '小公园开埠区是汕头老城的核心地标，以中山纪念亭为中心，放射状分布着安平路、升平路、国平路等骑楼街道。这里是全国唯一呈放射状格局的骑楼街道，也是中国大陆面积最大、保存最完好的骑楼建筑群。漫步其中，仿佛穿越回百年前的商埠繁华。开埠区内的汕头开埠文化陈列馆、侨批文物馆等展示了汕头作为近代中国最早开埠城市之一的历史文化。', '汕头市金平区安平路', '全天开放', '免费', 4.8, '["https://picsum.photos/id/1019/600/400","https://picsum.photos/id/1015/600/400","https://picsum.photos/id/1016/600/400","https://picsum.photos/id/1018/600/400"]', 'https://www.w3schools.com/html/mov_bbb.mp4', 23.3535, 116.6820, 1, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(2, '礐石风景区', '自然风光', '濠江区', '山海相依的省级风景名胜区，风景秀丽', '礐石风景区位于汕头港南岸，与市区隔海相望，是广东省省级风景名胜区。景区以海、山、石、洞为特色，有"山多奇石、海多美景"之称。主要景点包括飘然亭、垂虹洞、龙泉洞、白花尖大庙等。登上飘然亭可俯瞰汕头港全景，是观赏汕头城市天际线的最佳位置。景区内绿树成荫，空气清新，是市民休闲锻炼的好去处。', '汕头市濠江区礐石海旁路', '07:30-17:30', '15元', 4.5, '["https://picsum.photos/id/1019/600/400","https://picsum.photos/id/1020/600/400","https://picsum.photos/id/1021/600/400"]', '', 23.3280, 116.6720, 1, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(3, '南澳岛', '海岛度假', '南澳县', '广东唯一的海岛县，碧海蓝天，风光旖旎', '南澳岛是广东省唯一的海岛县，由南澳岛及周边37个岛屿组成。岛上有青澳湾、金银岛、总兵府、宋井、黄花山国家森林公园等景点。青澳湾被誉为"东方夏威夷"，月牙形的海湾沙白水清，是天然的海水浴场。南澳大桥全长11.08公里，连接大陆与海岛，本身就是一道壮观的风景线。岛上的风能发电场也是一道独特的风景。', '汕头市南澳县', '全天开放', '免费（部分景点收费）', 4.9, '["https://picsum.photos/id/1039/600/400","https://picsum.photos/id/1040/600/400","https://picsum.photos/id/1041/600/400"]', 'https://www.w3schools.com/html/mov_bbb.mp4', 23.2550, 117.0270, 1, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(4, '中山公园', '城市公园', '金平区', '汕头历史最悠久的公园，园内景色宜人', '中山公园始建于1926年，是汕头市历史最悠久的公园。公园位于市区中心，占地20多公顷，园内有玉带桥、牌楼、假山、动物园等设施。公园内的玉带桥是汕头标志性建筑之一，桥身如玉带横卧湖面，极具古典韵味。园内绿树成荫，湖水清澈，是市民晨练、散步、休闲的好去处。每年春节的花展更是吸引了大量游客前来观赏。', '汕头市金平区月眉路5号', '06:00-22:30', '免费', 4.3, '["https://picsum.photos/id/1043/600/400","https://picsum.photos/id/1044/600/400","https://picsum.photos/id/1045/600/400"]', '', 23.3610, 116.6850, 0, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(5, '妈屿岛', '海岛风光', '龙湖区', '汕头内海湾上的明珠，妈祖文化圣地', '妈屿岛位于汕头港出海口处，是汕头内海湾上的一颗明珠。岛上有两座妈祖庙，历史悠久，香火鼎盛，是潮汕地区妈祖文化的重要传承地。岛上的海水浴场沙质细腻，海水清澈。站在岛上可以远眺汕头港和礐石大桥，风景优美。近年来岛上进行了环境整治，新建了环岛步道和观景平台，成为市民周末休闲的好去处。', '汕头市龙湖区妈屿岛', '全天开放', '免费', 4.2, '["https://picsum.photos/id/1047/600/400","https://picsum.photos/id/1048/600/400","https://picsum.photos/id/1049/600/400"]', '', 23.3400, 116.7200, 0, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(6, '潮汕历史文化博览中心', '文化场馆', '濠江区', '展示潮汕文化精髓的现代化博览中心', '潮汕历史文化博览中心位于濠江区潮汕历史文化博览园内，是展示潮汕文化的重要场馆。中心建筑融合了传统潮汕建筑元素和现代设计理念，外观气势恢宏。馆内设有潮汕非物质文化遗产展示馆、潮汕华侨博物馆等，全面展示了潮汕文化的深厚底蕴和潮汕华侨的奋斗历程。红头船广场上的大型红头船雕塑是汕头的城市地标之一。', '汕头市濠江区潮汕历史文化博览园', '09:00-17:00（周一闭馆）', '免费', 4.6, '["https://picsum.photos/id/1050/600/400","https://picsum.photos/id/1051/600/400","https://picsum.photos/id/1052/600/400"]', '', 23.3100, 116.6900, 1, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(7, '莲花峰风景区', '自然风光', '潮阳区', '以海滨石景著称的风景区，文天祥遗迹', '莲花峰风景区位于潮阳区海门镇，以海滨石景著称。主峰莲花峰由五瓣巨石组成，状如莲花，故名。景区内有文天祥忠贤祠、古炮台、观海长廊等景点。相传南宋末年文天祥曾率军至此，望海叹叹，留下"莲花峰"题刻。站在峰顶远眺，海天一色，波澜壮阔，是观赏海上日出的绝佳位置。', '汕头市潮阳区海门镇', '08:00-17:30', '20元', 4.4, '["https://picsum.photos/id/1055/600/400","https://picsum.photos/id/1056/600/400","https://picsum.photos/id/1057/600/400"]', '', 23.1900, 116.6100, 0, 1700000000000);

INSERT INTO scenic_spots (id, name, category, area, description, detail, address, open_time, ticket_price, rating, images, video_url, latitude, longitude, is_hot, create_time) VALUES 
(8, '陈慈黉故居', '历史文化', '澄海区', '岭南第一侨宅，潮汕传统建筑艺术的瑰宝', '陈慈黉故居位于澄海区隆都镇，被誉为"岭南第一侨宅"，是潮汕地区规模最大的近现代家族建筑群。故居始建于1910年，历时近半个世纪建成，占地近3万平方米，共有厅房506间。建筑融合了潮汕传统建筑与西方建筑风格，木雕、石雕、嵌瓷等工艺精美绝伦。故居内的瓷砖多从意大利、西班牙进口，历经百年仍色彩鲜艳，是潮汕华侨文化的珍贵遗产。', '汕头市澄海区隆都镇前美村', '08:30-17:30', '25元', 4.7, '["https://picsum.photos/id/1060/600/400","https://picsum.photos/id/1061/600/400","https://picsum.photos/id/1062/600/400"]', '', 23.4800, 116.7600, 1, 1700000000000);

-- ============================================
-- 2. 美食数据 (foods)
-- ============================================
INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(1, '潮汕牛肉火锅', '火锅', '鲜嫩牛肉配沙茶酱，潮汕美食的代表作', '潮汕牛肉火锅是潮汕地区最具代表性的美食之一。与川渝火锅不同，潮汕牛肉火锅讲究的是食材的本味。选用当天现宰的黄牛，不同部位有不同的涮法：吊龙、匙柄、五花趾、胸口朥等，每个部位都有独特的口感。汤底清淡，以牛骨熬制，配以沙茶酱、普宁豆酱等蘸料，鲜嫩无比。潮汕人对牛肉的讲究程度堪称一绝，从宰杀到上桌不超过6小时。', '八合里海记牛肉店', '汕头市金平区八合里', '汕头市金平区八合里', '11:00-22:00', '80元/人', 4.9, '["https://picsum.photos/id/1080/400/300","https://picsum.photos/id/1081/400/300","https://picsum.photos/id/1082/400/300"]', '["沙茶酱","吊龙","手打牛肉丸"]', 1, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(2, '卤鹅', '卤味', '狮头鹅秘制卤制，潮汕卤味之王', '潮汕卤鹅选用澄海狮头鹅，这是中国最大的鹅种，成年公鹅可达10公斤以上。卤制工艺讲究，用八角、桂皮、丁香、蒜头等数十种香料熬制老卤，将整鹅放入卤水中慢火浸煮。卤好的鹅肉皮色金黄，肉质鲜嫩，肥而不腻。最珍贵的是鹅头和鹅肝，老鹅头更是潮汕人眼中的极品，价格不菲。逢年过节，潮汕人家必有一盘卤鹅。', '春梅鹅肉店', '汕头市金平区公园路', '汕头市金平区公园路', '09:00-21:00', '50元/人', 4.8, '["https://picsum.photos/id/1083/400/300","https://picsum.photos/id/1084/400/300","https://picsum.photos/id/1085/400/300"]', '["鹅头","鹅肝","鹅肉"]', 1, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(3, '肠粉', '早点', '米浆蒸制，皮薄馅多，潮汕早餐首选', '潮汕肠粉与广式肠粉不同，潮汕肠粉皮更薄，馅料更丰富。米浆在蒸笼上摊开，加入鸡蛋、猪肉末、虾仁、生菜等，蒸熟后淋上特制的卤汁和花生酱。潮汕肠粉的卤汁是灵魂，各家有各家的秘方，甜咸适中，香气四溢。在汕头，几乎每条街都有肠粉店，是市民最常吃的早餐之一。', '长平老姿娘夜粥肠粉', '汕头市金平区长平路', '汕头市金平区长平路', '06:00-14:00 17:00-02:00', '15元/人', 4.6, '["https://picsum.photos/id/1090/400/300","https://picsum.photos/id/1091/400/300","https://picsum.photos/id/1092/400/300"]', '["猪肉肠粉","虾仁肠粉","鸡蛋肠粉"]', 1, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(4, '粿条', '主食', '潮汕特色米制品，汤炒皆宜', '粿条是潮汕地区最常见的主食之一，用米浆蒸制而成，类似河粉但口感更软糯。粿条的吃法多样，最经典的是粿条汤，用猪骨熬制的汤底，加入猪肉片、猪肝、猪血、生菜等，汤鲜味美。炒粿条也是一绝，用猛火快炒，加入酱油、沙茶酱，镬气十足。在汕头，粿条店遍布大街小巷，是市民日常饮食的重要组成部分。', '飘香小吃店', '汕头市金平区国平路', '汕头市金平区国平路', '07:00-22:00', '20元/人', 4.5, '["https://picsum.photos/id/1070/400/300","https://picsum.photos/id/1071/400/300","https://picsum.photos/id/1072/400/300"]', '["猪杂粿条汤","炒粿条","沙茶粿条"]', 0, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(5, '蚝烙', '小吃', '鲜蚝煎制，外酥内嫩，潮汕经典小吃', '蚝烙是潮汕地区最经典的小吃之一，以鲜蚝为主料，加入薯粉、鸡蛋煎制而成。好的蚝烙要求外酥内嫩，蚝肉鲜甜饱满。煎制时用猪油，火候掌握是关键。上桌时配上鱼露和胡椒粉，鲜香四溢。汕头老城区的飘香小吃店、西天巷蚝烙都是老字号，每天都有食客排队等候。', '西天巷蚝烙', '汕头市金平区西天巷', '汕头市金平区西天巷', '10:00-22:00', '25元/人', 4.7, '["https://picsum.photos/id/1073/400/300","https://picsum.photos/id/1074/400/300","https://picsum.photos/id/1075/400/300"]', '["蚝烙","鱼露","沙茶"]', 1, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(6, '甜汤', '甜品', '潮式甜汤，清甜滋润，种类丰富', '潮汕甜汤是潮汕饮食文化的重要组成部分，种类繁多，有绿豆爽、清心丸、鸭母捻、姜薯汤、芋泥等数十种。其中鸭母捻是潮汕甜汤的代表，类似汤圆但形状如鸭蛋，馅料有绿豆沙、红豆沙、芝麻等，配以银耳、莲子、百合等，甜而不腻。潮汕人吃甜汤讲究时令，夏天喝绿豆爽消暑，冬天吃姜薯汤暖身。', '广场豆花甜汤', '汕头市金平区公园路', '汕头市金平区公园路', '09:00-23:00', '12元/人', 4.4, '["https://picsum.photos/id/1076/400/300","https://picsum.photos/id/1077/400/300","https://picsum.photos/id/1078/400/300"]', '["鸭母捻","绿豆爽","清心丸"]', 0, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(7, '砂锅粥', '粥品', '海鲜砂锅粥，鲜甜浓稠，宵夜首选', '潮汕砂锅粥以鲜甜浓稠著称，是潮汕人宵夜的首选。用砂锅慢火熬制，米粒开花，粥底浓稠。最经典的是砂锅海鲜粥，加入鲜虾、螃蟹、鲍鱼等海鲜，粥底吸收了海鲜的鲜甜，回味无穷。除了海鲜粥，还有砂锅鸡粥、砂锅田鸡粥等。在汕头，深夜的砂锅粥店灯火通明，食客络绎不绝，是汕头夜生活的一道风景线。', '适口砂锅粥', '汕头市龙湖区金砂东路', '汕头市龙湖区金砂东路', '17:00-03:00', '60元/人', 4.6, '["https://picsum.photos/id/1079/400/300","https://picsum.photos/id/1086/400/300","https://picsum.photos/id/1087/400/300"]', '["虾蟹粥","鲍鱼鸡粥","田鸡粥"]', 1, 1700000000000);

INSERT INTO foods (id, name, category, description, detail, shop_name, shop_address, address, business_hours, avg_price, rating, images, recommend, is_hot, create_time) VALUES 
(8, '猪肠胀糯米', '小吃', '糯米灌猪肠，甜咸交织，潮汕独特风味', '猪肠胀糯米是潮汕地区独有的传统小吃，将糯米、花生、香菇、虾米等馅料灌入洗净的猪肠中，蒸熟后切片，淋上特制的甜酱油。口感软糯，甜咸交织，风味独特。这道小吃在汕头已有上百年历史，是潮汕传统小吃的代表之一。在老城区的小吃店可以找到正宗的猪肠胀糯米，通常配上一碗猪杂汤，就是一顿地道的潮汕早餐。', '老妈宫粽球店', '汕头市金平区外马路', '汕头市金平区外马路', '07:00-20:00', '18元/人', 4.3, '["https://picsum.photos/id/1088/400/300","https://picsum.photos/id/1089/400/300","https://picsum.photos/id/1093/400/300"]', '["猪肠胀糯米","猪杂汤","粽球"]', 0, 1700000000000);

-- ============================================
-- 3. 攻略文章数据 (articles)
-- ============================================
INSERT INTO articles (id, title, category, summary, content, cover_image, author, publish_date, read_count, create_time) VALUES 
(1, '汕头三日游攻略', '旅游攻略', '三天玩转汕头，景点美食一网打尽', '第一天：老城区文化之旅\n上午游览小公园开埠区，感受百年骑楼风情，参观汕头开埠文化陈列馆。中午在老城区品尝地道潮汕小吃，推荐飘香小吃店、西天巷蚝烙。下午前往中山公园散步，然后到老妈宫参观。\n\n第二天：南澳岛海岛之旅\n早上驱车经南澳大桥前往南澳岛，上午游览青澳湾，享受阳光沙滩。中午品尝岛上海鲜大餐。下午参观总兵府、宋井等历史景点，傍晚在南澳大桥看日落。\n\n第三天：礐石山景+美食之旅\n上午前往礐石风景区，登山远眺汕头港全景。中午下山品尝潮汕牛肉火锅。下午参观潮汕历史文化博览中心，了解潮汕文化。晚上到龙眼路美食街大快朵颐，品尝砂锅粥、甜汤等潮汕美食。', 'https://picsum.photos/id/1015/600/300', '汕头旅游达人', '2024-10-15', 12580, 1700000000000);

INSERT INTO articles (id, title, category, summary, content, cover_image, author, publish_date, read_count, create_time) VALUES 
(2, '潮汕文化之旅', '文化介绍', '深入了解潮汕文化，感受千年传承', '潮汕文化是中华文化的重要分支，有着鲜明的地域特色。\n\n潮汕方言：潮汕话是汉语方言中最古老的一种，保留了大量古汉语的特征，被称为"古汉语的活化石"。\n\n潮汕工艺：潮汕木雕、潮绣、潮汕嵌瓷、潮汕剪纸等工艺闻名遐迩，其中潮汕木雕和潮绣被列入国家级非物质文化遗产。\n\n潮汕戏曲：潮剧是广东三大剧种之一，用潮汕方言演唱，唱腔优美，表演细腻，被列入国家级非物质文化遗产。\n\n潮汕饮食：潮汕菜是中国八大菜系之一粤菜的重要分支，以清淡鲜美著称。潮汕工夫茶更是中国茶文化的代表。\n\n潮汕建筑：潮汕传统建筑以"四点金"、"下山虎"为代表，装饰精美，嵌瓷、木雕、石雕工艺精湛。', 'https://picsum.photos/id/1040/600/300', '潮汕文化研究', '2024-09-20', 8930, 1700000000000);

INSERT INTO articles (id, title, category, summary, content, cover_image, author, publish_date, read_count, create_time) VALUES 
(3, '汕头交通指南', '交通指南', '飞机高铁自驾，多种方式到达汕头', '飞机：\n汕头揭阳潮汕国际机场位于揭阳市，距离汕头市区约40公里，有机场大巴直达汕头市区。\n\n高铁：\n汕头站是厦深铁路的重要站点，从广州南站乘坐高铁约2.5小时可达汕头。\n\n自驾：\n沈海高速、汕昆高速等多条高速公路经过汕头，自驾出行方便。前往南澳岛需经南澳大桥。\n\n市内交通：\n汕头市内公交线路覆盖主要景点，出租车起步价7元。建议使用网约车出行更加方便。', 'https://picsum.photos/id/1036/600/300', '汕头旅游局', '2024-11-01', 15620, 1700000000000);

INSERT INTO articles (id, title, category, summary, content, cover_image, author, publish_date, read_count, create_time) VALUES 
(4, '汕头住宿推荐', '住宿推荐', '从经济型到豪华酒店，满足不同需求', '豪华酒店：\n1. 汕头君华大酒店 - 位于市中心，五星级\n2. 汕头帝豪酒店 - 海景房可观赏汕头港美景\n3. 南澳岛度假酒店 - 岛上高端度假选择\n\n中档酒店：\n1. 汕头金海湾大酒店 - 性价比高\n2. 如家酒店（小公园店） - 靠近老城区\n3. 汕头国际大酒店 - 老牌酒店\n\n特色民宿：\n1. 老城区骑楼民宿 - 体验百年骑楼生活\n2. 南澳岛海景民宿 - 推窗见海\n3. 潮汕古村落民宿 - 感受乡村慢生活', 'https://picsum.photos/id/1043/600/300', '汕头旅游达人', '2024-10-28', 6850, 1700000000000);

INSERT INTO articles (id, title, category, summary, content, cover_image, author, publish_date, read_count, create_time) VALUES 
(5, '南澳岛自驾攻略', '旅游攻略', '自驾环岛游，发现南澳最美风景', '路线规划：\n南澳大桥→后宅镇→青澳湾→北回归线标志塔→金银岛→总兵府→宋井→风能发电场→南澳大桥\n\n必游景点：\n1. 青澳湾 - 东方夏威夷\n2. 北回归线标志塔 - 自然之门\n3. 金银岛 - 传说中海盗藏宝之地\n4. 总兵府 - 明清时期南澳总兵驻地\n5. 宋井 - 海边淡水奇观\n\n注意事项：\n1. 南澳大桥限速80km/h\n2. 夏季注意防晒\n3. 岛上加油站较少，建议提前加满油', 'https://picsum.photos/id/1039/600/300', '自驾游达人', '2024-10-05', 9420, 1700000000000);

INSERT INTO articles (id, title, category, summary, content, cover_image, author, publish_date, read_count, create_time) VALUES 
(6, '潮汕美食地图', '旅游攻略', '跟着美食地图，吃遍潮汕', '金平区（老城区）：\n- 八合里海记牛肉店 - 潮汕牛肉火锅\n- 西天巷蚝烙 - 传统蚝烙\n- 飘香小吃店 - 各类潮汕小吃\n- 广场豆花甜汤 - 潮汕甜汤\n\n龙湖区：\n- 适口砂锅粥 - 海鲜砂锅粥\n\n濠江区：\n- 礐石海鲜街 - 新鲜海鲜\n\n南澳县：\n- 后宅海鲜大排档 - 岛上海鲜\n\n美食Tips：\n1. 汕头美食以早餐和宵夜最为丰富\n2. 老城区集中了最多老字号\n3. 建议避开节假日高峰期', 'https://picsum.photos/id/1060/600/300', '美食探店达人', '2024-11-10', 18360, 1700000000000);

-- ============================================
-- 4. 轮播Banner数据 (banners)
-- ============================================
INSERT INTO banners (id, image, title, link_type, link_id) VALUES 
(1, 'https://picsum.photos/id/1015/800/400', '汕头·海滨之城', 'scenic', 3);
INSERT INTO banners (id, image, title, link_type, link_id) VALUES 
(2, 'https://picsum.photos/id/1039/800/400', '南澳岛·碧海蓝天', 'scenic', 3);
INSERT INTO banners (id, image, title, link_type, link_id) VALUES 
(3, 'https://picsum.photos/id/1060/800/400', '潮汕美食·鲜嫩美味', 'food', 1);
INSERT INTO banners (id, image, title, link_type, link_id) VALUES 
(4, 'https://picsum.photos/id/1036/800/400', '小公园·百年骑楼', 'scenic', 1);

-- ============================================
-- 5. 默认用户数据 (users)
-- ============================================
INSERT INTO users (user_id, user_name, password, nick_name, avatar) VALUES ('1001', 'admin', '123456', '汕头旅行者', '');

-- ============================================
-- 数据初始化完成标记
-- ============================================
