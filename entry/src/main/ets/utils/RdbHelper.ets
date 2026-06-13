import { relationalStore } from '@kit.ArkData'
import { Constants } from '../common/Constants'
import { ScenicSpot } from '../model/ScenicSpot'
import { Food } from '../model/Food'
import { Article } from '../model/Article'
import { BannerItem, FavoriteItem, WeatherInfo, Comment, NotificationItem } from '../model/Common'

const SQL_CREATE_SCENIC = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_SCENIC_SPOTS} (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT '',
  area TEXT NOT NULL DEFAULT '',
  description TEXT NOT NULL DEFAULT '',
  detail TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '',
  open_time TEXT NOT NULL DEFAULT '',
  ticket_price TEXT NOT NULL DEFAULT '',
  rating REAL NOT NULL DEFAULT 0,
  images TEXT NOT NULL DEFAULT '',
  video_url TEXT NOT NULL DEFAULT '',
  latitude REAL NOT NULL DEFAULT 0,
  longitude REAL NOT NULL DEFAULT 0,
  is_hot INTEGER NOT NULL DEFAULT 0,
  create_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_FOODS = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_FOODS} (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT '',
  description TEXT NOT NULL DEFAULT '',
  detail TEXT NOT NULL DEFAULT '',
  shop_name TEXT NOT NULL DEFAULT '',
  shop_address TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '',
  business_hours TEXT NOT NULL DEFAULT '',
  avg_price TEXT NOT NULL DEFAULT '',
  rating REAL NOT NULL DEFAULT 0,
  images TEXT NOT NULL DEFAULT '',
  recommend TEXT NOT NULL DEFAULT '',
  latitude REAL NOT NULL DEFAULT 0,
  longitude REAL NOT NULL DEFAULT 0,
  is_hot INTEGER NOT NULL DEFAULT 0,
  create_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_ARTICLES = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_ARTICLES} (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT '',
  summary TEXT NOT NULL DEFAULT '',
  content TEXT NOT NULL DEFAULT '',
  cover_image TEXT NOT NULL DEFAULT '',
  author TEXT NOT NULL DEFAULT '',
  publish_date TEXT NOT NULL DEFAULT '',
  read_count INTEGER NOT NULL DEFAULT 0,
  create_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_FAVORITES = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_FAVORITES} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,
  item_id INTEGER NOT NULL,
  item_name TEXT NOT NULL DEFAULT '',
  item_image TEXT NOT NULL DEFAULT '',
  create_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_HISTORY = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_HISTORY} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,
  item_id INTEGER NOT NULL,
  item_name TEXT NOT NULL DEFAULT '',
  item_image TEXT NOT NULL DEFAULT '',
  view_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_USERS = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_USERS} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL UNIQUE,
  user_name TEXT NOT NULL,
  password TEXT NOT NULL,
  nick_name TEXT NOT NULL,
  avatar TEXT NOT NULL DEFAULT ''
)`

const SQL_CREATE_BANNERS = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_BANNERS} (
  id INTEGER PRIMARY KEY,
  image TEXT NOT NULL,
  title TEXT NOT NULL,
  link_type TEXT NOT NULL,
  link_id INTEGER NOT NULL
)`

const SQL_CREATE_COMMENTS = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_COMMENTS} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,
  item_id INTEGER NOT NULL,
  content TEXT NOT NULL,
  nick_name TEXT NOT NULL DEFAULT '',
  create_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_NOTIFICATIONS = `CREATE TABLE IF NOT EXISTS ${Constants.TABLE_NOTIFICATIONS} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  type TEXT NOT NULL DEFAULT 'system',
  is_read INTEGER NOT NULL DEFAULT 0,
  create_time INTEGER NOT NULL DEFAULT 0
)`

const SQL_CREATE_INDEX_SCENIC_NAME = `CREATE INDEX IF NOT EXISTS idx_scenic_name ON ${Constants.TABLE_SCENIC_SPOTS}(name)`
const SQL_CREATE_INDEX_SCENIC_HOT = `CREATE INDEX IF NOT EXISTS idx_scenic_hot ON ${Constants.TABLE_SCENIC_SPOTS}(is_hot)`
const SQL_CREATE_INDEX_FOOD_NAME = `CREATE INDEX IF NOT EXISTS idx_food_name ON ${Constants.TABLE_FOODS}(name)`
const SQL_CREATE_INDEX_FAV_USER = `CREATE INDEX IF NOT EXISTS idx_fav_user ON ${Constants.TABLE_FAVORITES}(user_id, type, item_id)`
const SQL_CREATE_INDEX_HIST_USER = `CREATE INDEX IF NOT EXISTS idx_hist_user ON ${Constants.TABLE_HISTORY}(user_id, view_time)`
const SQL_CREATE_INDEX_COMMENT_ITEM = `CREATE INDEX IF NOT EXISTS idx_comment_item ON ${Constants.TABLE_COMMENTS}(type, item_id)`
const SQL_CREATE_INDEX_NOTIF_USER = `CREATE INDEX IF NOT EXISTS idx_notif_read ON ${Constants.TABLE_NOTIFICATIONS}(is_read)`

export class RdbHelper {
  private static instance: RdbHelper
  private rdbStore: relationalStore.RdbStore | null = null

  static getInstance(): RdbHelper {
    if (!RdbHelper.instance) {
      RdbHelper.instance = new RdbHelper()
    }
    return RdbHelper.instance
  }

  async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: Constants.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S3
    }
    this.rdbStore = await relationalStore.getRdbStore(context, config)
    console.info('[RdbHelper] getRdbStore success')
    await this.createTables()
    console.info('[RdbHelper] createTables success')
    await this.initData(context)
    console.info('[RdbHelper] initData success')
  }

  private async createTables(): Promise<void> {
    if (!this.rdbStore) return
    try {
      await this.rdbStore.executeSql(SQL_CREATE_SCENIC)
      await this.rdbStore.executeSql(SQL_CREATE_FOODS)
      await this.rdbStore.executeSql(SQL_CREATE_ARTICLES)
      await this.rdbStore.executeSql(SQL_CREATE_FAVORITES)
      await this.rdbStore.executeSql(SQL_CREATE_HISTORY)
      await this.rdbStore.executeSql(SQL_CREATE_USERS)
      await this.rdbStore.executeSql(SQL_CREATE_BANNERS)
      await this.rdbStore.executeSql(SQL_CREATE_COMMENTS)
      await this.rdbStore.executeSql(SQL_CREATE_NOTIFICATIONS)
    } catch (e) {
      console.error('[RdbHelper] createTables error: ' + JSON.stringify(e))
    }
    try {
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_SCENIC_NAME)
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_SCENIC_HOT)
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_FOOD_NAME)
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_FAV_USER)
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_HIST_USER)
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_COMMENT_ITEM)
      await this.rdbStore.executeSql(SQL_CREATE_INDEX_NOTIF_USER)
    } catch (e) {
      console.error('[RdbHelper] createIndex error (non-fatal): ' + JSON.stringify(e))
    }
  }

  private async initData(context: Context): Promise<void> {
    if (!this.rdbStore) return
    try {
      const count = await this.getTableCount(Constants.TABLE_SCENIC_SPOTS)
      console.info('[RdbHelper] scenic_spots count: ' + count)
      if (count > 0) {
        console.info('[RdbHelper] data already initialized, skip')
        return
      }
      console.info('[RdbHelper] executing seed data...')
      await this.initSeedData()
      console.info('[RdbHelper] seed data initialized successfully')
    } catch (e) {
      console.error('[RdbHelper] initData error: ' + JSON.stringify(e))
    }
  }

  private async initSeedData(): Promise<void> {
    if (!this.rdbStore) return
    const now = Date.now()
    try {
      // 景点数据（图片使用 local: 前缀，ImageUtil 会自动解析为 $r('app.media.xxx')）
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (1,'小公园开埠区','历史文化','金平区','汕头老城区核心，保留着中国最大的骑楼建筑群','小公园开埠区是汕头老城的核心地标，以中山纪念亭为中心，放射状分布着安平路、升平路、国平路等骑楼街道','汕头市金平区安平路','全天开放','免费',4.8,'["local:xiaogongyuan_1","local:xiaogongyuan_2","local:xiaogongyuan_3"]','',23.3535,116.6820,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (2,'礐石风景区','自然风光','濠江区','山海相依的省级风景名胜区，风景秀丽','礐石风景区位于汕头港南岸，与市区隔海相望，是广东省省级风景名胜区','汕头市濠江区礐石海旁路','07:30-17:30','15元',4.5,'["local:queshi_1","local:queshi_2","local:queshi_3"]','',23.3280,116.6720,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (3,'南澳岛','海岛度假','南澳县','广东唯一的海岛县，碧海蓝天，风光旖旎','南澳岛是广东省唯一的海岛县，由南澳岛及周边37个岛屿组成','汕头市南澳县','全天开放','免费（部分景点收费）',4.9,'["local:nanao_1","local:nanao_2","local:nanao_3"]','',23.2550,117.0270,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (4,'中山公园','城市公园','金平区','汕头历史最悠久的公园，园内景色宜人','中山公园始建于1926年，是汕头市历史最悠久的公园','汕头市金平区月眉路5号','06:00-22:30','免费',4.3,'["local:zhongshan_1","local:zhongshan_2","local:zhongshan_3"]','',23.3610,116.6850,0,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (5,'妈屿岛','海岛风光','龙湖区','汕头内海湾上的明珠，妈祖文化圣地','妈屿岛位于汕头港出海口处，是汕头内海湾上的一颗明珠','汕头市龙湖区妈屿岛','全天开放','免费',4.2,'["local:mayu_1","local:mayu_2","local:mayu_3"]','',23.3400,116.7200,0,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (6,'潮汕历史文化博览中心','文化场馆','濠江区','展示潮汕文化精髓的现代化博览中心','潮汕历史文化博览中心位于濠江区潮汕历史文化博览园内','汕头市濠江区潮汕历史文化博览园','09:00-17:00（周一闭馆）','免费',4.6,'["local:chaoshan_1","local:chaoshan_2","local:chaoshan_3"]','',23.3100,116.6900,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (7,'莲花峰风景区','自然风光','潮阳区','以海滨石景著称的风景区，文天祥遗迹','莲花峰风景区位于潮阳区海门镇，以海滨石景著称','汕头市潮阳区海门镇','08:00-17:30','20元',4.4,'["local:lianhua_1","local:lianhua_2","local:lianhua_3"]','',23.1900,116.6100,0,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_SCENIC_SPOTS} (id,name,category,area,description,detail,address,open_time,ticket_price,rating,images,video_url,latitude,longitude,is_hot,create_time) VALUES (8,'陈慈黉故居','历史文化','澄海区','岭南第一侨宅，潮汕传统建筑艺术的瑰宝','陈慈黉故居位于澄海区隆都镇，被誉为岭南第一侨宅','汕头市澄海区隆都镇前美村','08:30-17:30','25元',4.7,'["local:chencihong_1","local:chencihong_2","local:chencihong_3"]','',23.4800,116.7600,1,${now})`)
      console.info('[RdbHelper] scenic_spots inserted')
      // 美食数据
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (1,'潮汕牛肉火锅','火锅','鲜嫩牛肉配沙茶酱，潮汕美食的代表作','潮汕牛肉火锅是潮汕地区最具代表性的美食之一','八合里海记牛肉店','汕头市金平区八合里','汕头市金平区八合里','11:00-22:00','80元/人',4.9,'["local:niurouhuoguo_1","local:niurouhuoguo_2","local:niurouhuoguo_3"]','["沙茶酱","吊龙","手打牛肉丸"]',23.3580,116.6850,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (2,'卤鹅','卤味','狮头鹅秘制卤制，潮汕卤味之王','潮汕卤鹅选用澄海狮头鹅，这是中国最大的鹅种','春梅鹅肉店','汕头市金平区公园路','汕头市金平区公园路','09:00-21:00','50元/人',4.8,'["local:lue_1","local:lue_2","local:lue_3"]','["鹅头","鹅肝","鹅肉"]',23.3620,116.6880,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (3,'肠粉','早点','米浆蒸制，皮薄馅多，潮汕早餐首选','潮汕肠粉与广式肠粉不同，潮汕肠粉皮更薄','长平老姿娘夜粥肠粉','汕头市金平区长平路','汕头市金平区长平路','06:00-14:00 17:00-02:00','15元/人',4.6,'["local:changfen_1","local:changfen_2","local:changfen_3"]','["猪肉肠粉","虾仁肠粉","鸡蛋肠粉"]',23.3650,116.6950,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (4,'粿条','主食','潮汕特色米制品，汤炒皆宜','粿条是潮汕地区最常见的主食之一','飘香小吃店','汕头市金平区国平路','汕头市金平区国平路','07:00-22:00','20元/人',4.5,'["local:guotiao_1","local:guotiao_2","local:guotiao_3"]','["猪杂粿条汤","炒粿条","沙茶粿条"]',23.3550,116.6800,0,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (5,'蚝烙','小吃','鲜蚝煎制，外酥内嫩，潮汕经典小吃','潮汕蚝烙是潮汕地区最经典的小吃之一','西天巷蚝烙','汕头市金平区西天巷','汕头市金平区西天巷','10:00-22:00','25元/人',4.7,'["local:haolao_1","local:haolao_2","local:haolao_3"]','["蚝烙","鱼露","沙茶"]',23.3500,116.6740,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (6,'甜汤','甜品','潮式甜汤，清甜滋润，种类丰富','潮汕甜汤是潮汕饮食文化的重要组成部分','广场豆花甜汤','汕头市金平区公园路','汕头市金平区公园路','09:00-23:00','12元/人',4.4,'["local:tiantang_1","local:tiantang_2","local:tiantang_3"]','["鸭母捻","绿豆爽","清心丸"]',23.3600,116.6900,0,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (7,'砂锅粥','粥品','海鲜砂锅粥，鲜甜浓稠，宵夜首选','潮汕砂锅粥以鲜甜浓稠著称，是潮汕人宵夜的首选','适口砂锅粥','汕头市龙湖区金砂东路','汕头市龙湖区金砂东路','17:00-03:00','60元/人',4.6,'["local:shaguozhou_1","local:shaguozhou_2","local:shaguozhou_3"]','["虾蟹粥","鲍鱼鸡粥","田鸡粥"]',23.3720,116.7200,1,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_FOODS} (id,name,category,description,detail,shop_name,shop_address,address,business_hours,avg_price,rating,images,recommend,latitude,longitude,is_hot,create_time) VALUES (8,'猪肠胀糯米','小吃','糯米灌猪肠，甜咸交织，潮汕独特风味','猪肠胀糯米是潮汕地区独有的传统小吃','老妈宫粽球店','汕头市金平区外马路','汕头市金平区外马路','07:00-20:00','18元/人',4.3,'["local:zhuchangzhuangnuomi_1","local:zhuchangzhuangnuomi_2","local:zhuchangzhuangnuomi_3"]','["猪肠胀糯米","猪杂汤","粽球"]',23.3470,116.6680,0,${now})`)
      console.info('[RdbHelper] foods inserted')
      // 攻略文章
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_ARTICLES} (id,title,category,summary,content,cover_image,author,publish_date,read_count,create_time) VALUES (1,'汕头三日游攻略','旅游攻略','三天玩转汕头，景点美食一网打尽','【第一天：老城区文化之旅】\\n\\n08:00-09:30 早餐：西天巷蚝烙\\n地址：金平区镇邦路28号\\n汕头最正宗的蚝烙老店，外酥内嫩，薯粉Q弹配上鲜甜海蛎，蘸上鱼露一口下去满嘴鲜香。建议加一份猪血汤，人均25元。\\n\\n09:30-12:00 小公园开埠区\\n地址：金平区安平路、国平路、升平路交汇处\\n门票：免费\\n全国唯一呈放射状格局的骑楼建筑群，漫步百年骑楼街道，感受1860年开埠以来的商埠记忆。推荐路线：中山纪念亭→南生百货大楼→汕头开埠文化陈列馆（免费，9:00-17:00周一闭馆）→汕头邮政总局大楼（百年历史建筑）。全程步行约1.5小时，拍照打卡约2小时。\\n\\n12:00-13:00 午餐：老妈宫粽球\\n地址：金平区外马路老妈宫旁\\n汕头最老的粽球店，甜咸双拼是必点。咸粽有虾米、香菇、猪肉、蛋黄，甜粽有豆沙、水晶馅，15元/个。加一碗猪杂汤，人均20元管饱。\\n\\n13:00-15:00 中山公园\\n地址：金平区月眉路5号\\n门票：免费\\n汕头历史最悠久的公园，玉带桥、牌楼、假山三大标志性景观。园内绿树成荫，适合悠闲散步。公园旁的牛肉火锅一条街可以提前踩点。\\n\\n15:00-17:00 汕头市博物馆\\n地址：金平区中山路\\n门票：免费（需预约）\\n了解潮汕历史文化的最佳去处，馆藏潮绣、木雕、陶瓷等珍贵文物。开放时间9:00-17:00，周一闭馆。\\n\\n17:30-20:00 晚餐：镇邦路美食街\\n地址：金平区镇邦路\\n一条街吃遍潮汕！推荐路线：\\n· 飘香小吃店→蚝烙30元\\n· 爱西干面→干面+猪血汤套餐20元\\n· 广场豆花甜汤→豆花10元\\n· 老姿娘夜粥→生腌血蚶+白粥50元\\n人均60-80元可以吃到撑，建议多人分食，每样尝一点。\\n\\n20:00-21:30 海滨长廊散步\\n地址：金平区海滨路\\n饭后消食好去处，沿汕头湾漫步，远眺礐石大桥和对岸礐石山夜景，海风拂面非常惬意。\\n\\n【第二天：南澳岛海岛之旅】\\n\\n07:30-08:30 出发前往南澳\\n自驾：市区→南澳大桥，约1小时\\n公交：乘坐105路（汕头汽车总站→南澳后宅），票价15元，约1.5小时\\n\\n08:30-09:30 南澳大桥\\n全长11.08公里的跨海大桥，建议上午9点前上桥，光线最佳，海面波光粼粼非常出片。桥上限速80km/h，注意不要停车拍照。\\n\\n09:30-11:00 后宅镇+海鲜早餐\\n地址：南澳县后宅镇\\n上岛后先到后宅镇吃早餐。推荐：\\n· 南澳本港紫菜炒饭：紫菜鲜香、米饭粒粒分明，25元\\n· 海胆蒸蛋：海胆鲜甜+蛋羹嫩滑，35元\\n· 鱼丸汤：手打鱼丸弹牙爽口，15元\\n\\n11:00-12:00 宋井\\n地址：南澳县云澳镇\\n门票：16元\\n海边古井，淡水与海水仅一石之隔，千年不枯，是南澳一大奇观。参观约40分钟。\\n\\n12:30-15:00 青澳湾\\n地址：南澳县青澳湾\\n门票：免费\\n被誉为"东方夏威夷"，月牙形海湾沙质细腻、海水清澈。建议下午3-5点游玩，避开正午烈日。沙滩旁有淋浴更衣设施（收费10元）。可游泳、沙滩排球、摩托艇（自费）。\\n\\n15:00-15:30 北回归线标志塔"自然之门"\\n地址：青澳湾北回归线广场\\n门票：免费\\n造型如一扇打开的大门，夏至日正午阳光会穿过门洞直射地面，非常神奇。必打卡拍照点。\\n\\n16:00-17:00 风车山日落\\n地址：沿环岛路往山上开约15分钟\\n48座巨型风车矗立山脊，傍晚时分夕阳+风车+大海的组合是南澳最经典画面。建议17:00前到达占位。\\n\\n17:30-19:00 晚餐：后宅镇海鲜大排档\\n推荐：许大姐的菜（白灼大虾、炒薄壳，人均60元），或任意海鲜大排档（清蒸石斑鱼、白灼大虾、紫菜蛋花汤，人均80-120元）\\n\\n19:00 返程或留宿\\n自驾返程约1.5小时回市区。如留宿青澳湾民宿，推窗见海，第二天看日出。\\n\\n【第三天：礐石山景+美食收尾】\\n\\n08:00-09:00 早餐：肠粉\\n地址：金平区任意肠粉店\\n汕头肠粉和广式肠粉完全不同，皮薄馅多，浇上特制卤汁，加蛋加肉加菜，8-12元一份，是汕头人最日常的早餐。推荐：长平老姿娘肠粉、金新肠粉。\\n\\n09:00-12:00 礐石风景名胜区\\n地址：濠江区礐石海旁路\\n交通：广场码头乘轮渡（船票5元，10分钟一班），或自驾经礐石大桥\\n门票：塔山景区15元，焰峰景区10元\\n登飘然亭俯瞰汕头湾全景，垂虹洞、连环洞是天然花岗岩洞群，清凉幽静。全程步行约2-3小时，建议穿运动鞋。\\n\\n12:00-13:30 午餐：陈慈黉故居+隆都美食\\n地址：澄海区隆都镇\\n参观"岭南第一侨宅"（门票35元，506间房间的超级豪宅），然后在隆都镇品尝：\\n· 正宗隆江猪脚饭：猪脚软烂入味，25元\\n· 卤鹅饭：澄海狮头鹅，鹅肉紧实多汁，30元\\n· 粿汁：米浆薄片+卤汁+各种配料，10元\\n\\n14:00-15:30 达濠古城\\n地址：濠江区达濠街道\\n门票：免费\\n保存完好的清代海防古城，城墙、城门、古街巷都很有味道。达濠鱼饭是必尝特产，用盐水煮熟的各种海鱼，冷吃蘸豆酱，鲜味十足。\\n\\n16:00-17:00 返程扫货\\n到老城区采购手信：\\n· 达濠李仔鱼饭：真空包装可带走，50-80元/盒\\n· 老山合猪肉脯：汕头老字号，35元/包\\n· 荣诚饼家老婆饼：酥皮+冬瓜馅，25元/盒\\n· 皇城砂锅粥调料包：回家也能煮出潮汕味，20元/包\\n\\n17:30 返程\\n三天行程圆满结束！','local:article_santiryou','汕头旅游达人','2024-10-15',12580,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_ARTICLES} (id,title,category,summary,content,cover_image,author,publish_date,read_count,create_time) VALUES (2,'潮汕文化之旅','文化介绍','深入了解潮汕文化，感受千年传承','【潮汕方言——古汉语的活化石】\\n\\n潮汕话保留了大量古汉语特征，有8个声调，是研究古音韵的珍贵活标本。"食饭未？"（吃饭了吗？）、"雅死"（漂亮极了）这些日常用语，穿越千年依然鲜活。潮汕话不仅是交流工具，更是海外潮人认祖归宗的文化密码。\\n\\n【潮汕工艺——巧夺天工的民间绝技】\\n\\n潮绣：中国四大名绣中粤绣的重要分支，以金银线镶色、立体浮雕式刺绣著称，作品金碧辉煌，多用于庙宇装饰和婚嫁礼服。\\n\\n潮州木雕：以多层次镂空雕法闻名，一层叠一层，最精细处可达六七层镂空，堪称"木上绣花"。己略黄公祠的木雕是登峰造极之作。\\n\\n大吴泥塑：源于南宋，以戏曲人物造型见长，面部表情生动传神，衣纹流畅自然，被列为国家级非物质文化遗产。\\n\\n【潮汕戏曲——丝竹管弦绕梁三日】\\n\\n潮剧是用潮汕方言演唱的地方戏曲，有500多年历史，唱腔优美细腻，表演程式独特。经典剧目《荔镜记》（陈三五娘）讲述了一段跨越阶级的爱情故事，是潮剧的镇山之宝。每年妈祖诞辰、关帝诞等民俗节日，潮剧演出是必不可少的重头戏。\\n\\n【潮汕饮食——舌尖上的非遗】\\n\\n潮汕饮食文化博大精深：工夫茶是潮汕人的待客之道，"关公巡城""韩信点兵"的冲泡手法行云流水；潮汕卤味以秘制卤水慢火熬制，卤鹅、卤猪脚香飘四溢；潮汕粿品有上百种，红桃粿、鼠曲粿、鲎粿各具寓意，逢年过节必备。\\n\\n【潮汕建筑——中西合璧的侨乡印记】\\n\\n"四点金""下山虎"是传统潮汕民居的基本格局，中轴对称、天井采光。而汕头老城区的骑楼群则是中西合璧的典范，巴洛克山花、罗马柱式与潮汕灰塑、嵌瓷共冶一炉，形成了独特的"汕头风格"。陈慈黉故居更是将这种融合推向极致，506间房间的豪宅被誉为"岭南第一侨宅"。','local:article_chaoshanwenhua','潮汕文化研究','2024-09-20',8930,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_ARTICLES} (id,title,category,summary,content,cover_image,author,publish_date,read_count,create_time) VALUES (3,'汕头交通指南','交通指南','以万象城为中心辐射各景点+小公园周边步行骑行全攻略','[IMG:local:article_jiaotongzhinan_map]\\n\\n【交通地图总览】\\n\\n上图是以汕头市中心"万象城"为原点的景点交通辐射图，标注了从市区到各主要景点的距离和出行方式。同时以"小公园"老城区为中心，标注了步行/骑行可达的周边景点。一张图看懂汕头怎么走！\\n\\n【从市区出发——打车/驾车时间】\\n\\n· 揭阳潮汕国际机场 → 打车45分钟（约45公里）\\n· 南澳岛 → 驾车40分钟（经南澳大桥，约50公里）\\n· 妈屿岛 → 打车15分钟（经海湾大桥）\\n· 东海岸公园 → 打车20分钟（新城区沿海带）\\n· 潮博馆 → 打车22分钟（濠江区）\\n· 汕头站 → 打车15分钟（龙湖区泰山路）\\n\\n【从小公园出发——步行/骑行时间】\\n\\n小公园是汕头老城区的核心地标，周边景点步行可达：\\n\\n· 邮政总局 → 步行1分钟 / 步行7分钟\\n  百年历史建筑，全国最早的三座邮局之一。从小公园中山纪念亭往东走1-2分钟即可到达。免费参观。\\n\\n· 开埠文化馆 → 步行8分钟\\n  了解汕头1860年开埠历史的最佳去处，位于外马路。免费开放（周一闭馆）。\\n\\n· 西堤公园 → 骑行20分钟\\n  位于老城西端海滨，可远眺礐石山和对岸景色，是观赏日落的绝佳位置。\\n\\n· 礐石风景区 → 广场轮渡4分钟 + 骑行5分钟\\n  从广场码头乘轮渡到礐石码头（船票5元），上岸后步行或骑行即可到达景区入口。这是汕头最经典的渡海体验！\\n\\n· 龙眼南路美食街 → 骑行5分钟\\n  小公园往南骑5分钟就是龙眼南路，甘草水果、各种小吃聚集地。\\n\\n· 南滨公园 → 骑行13分钟 / 打车11分钟\\n  位于礐石大桥南侧，可俯瞰汕头湾全景，适合傍晚散步。\\n\\n【飞机——揭阳潮汕国际机场】\\n\\n机场信息\\n· 机场代码：JYA\\n· 地址：揭阳市榕城区登岗镇\\n· 距汕头市区约45公里\\n\\n机场→汕头市区（多种方式）：\\n· 机场大巴：汕头线每30分钟一班，票价25元，终点站汕头汽车总站\\n· 出租车：约120-150元，走汕昆高速约40分钟\\n· 网约车：约100-130元，建议提前叫车\\n· 拼车：机场出口有拼车点，30-40元/人\\n\\n【高铁——两个站点选择】\\n\\n汕头站（首选，距小公园打车15分钟）\\n· 地址：龙湖区泰山路\\n· 到达路线：\\n  · 广州南→汕头站：约2.5小时，二等座约190元，每日约20趟\\n  · 深圳北→汕头站：约2小时，二等座约130元，每日约15趟\\n  · 厦门北→汕头站：约1.5小时，二等座约80元，每日约10趟\\n  · 梅州西→汕头站：约1小时，二等座约55元\\n· 出站交通：公交2路→小公园（约20分钟）、11路→人民广场（约15分钟）\\n\\n潮汕站（备选，距汕头市区30公里）\\n· 到达后换乘专线大巴→汕头汽车总站，票价15元，约40分钟\\n\\n【自驾——高速路线详解】\\n\\n广州→汕头（约5小时，420公里）\\n· 路线：广州→华南快速→广河高速→汕湛高速→揭普惠高速→汕昆高速→汕头\\n· 收费：约200元\\n\\n深圳→汕头（约4小时，330公里）\\n· 路线：深圳→沈海高速→深汕高速→汕汾高速→汕头\\n· 注意：深汕高速节假日严重拥堵，建议绕行潮惠高速\\n\\n厦门→汕头（约3小时，250公里）\\n· 路线：厦门→沈海高速→汕汾高速→汕头\\n\\n梅州→汕头（约3小时，180公里）\\n· 路线：梅州→汕昆高速→汕头\\n\\n【市内公共交通】\\n\\n公交车（票价2元，运营时间6:30-22:30）\\n· 1路：人民广场→礐石风景区（经轮渡码头）\\n· 2路：火车站→小公园（老城区核心）\\n· 4路：火车站→中山公园\\n· 11路：火车站→人民广场\\n· 105路：汕头汽车总站→南澳后宅镇（去南澳岛必坐），票价15元\\n\\n轮渡（广场码头→礐石码头）\\n· 票价：5元，班次约10分钟一班，运营时间6:30-22:00\\n· 10分钟横渡汕头湾，可近距离观赏礐石大桥\\n\\n出租车/网约车\\n· 起步价8元/2公里，跳表1.8元/公里，燃油附加费1元\\n· 市区主要景点间车费约10-25元\\n\\n共享单车/电动车\\n· 老城区景点间骑行非常方便，1.5元/30分钟\\n· 推荐：小公园周边景点全部可以骑行到达！\\n\\n【景点间快速导航】\\n\\n· 市区→小公园：公交2路/11路，或打车10元\\n· 市区→礐石风景区：轮渡5元，或公交1路\\n· 市区→南澳岛：公交105路15元，或自驾1小时\\n· 市区→妈屿岛：打车15分钟，或公交19路\\n· 市区→东海岸公园：打车20分钟，或公交49路\\n· 市区→潮博馆：打车22分钟，或公交35B路\\n\\n【出行省钱攻略】\\n\\n1. 老城区景点集中（小公园→邮政总局→开埠文化馆→西堤公园），全程步行或骑行即可\\n2. 礐石风景区推荐坐轮渡（5元），比绕道开车划算太多\\n3. 去南澳岛坐公交105路（15元），比自驾省油费+过桥费\\n4. 共享电动车在老城区是最灵活的出行方式','local:article_jiaotongzhinan','汕头旅游局','2024-11-01',15620,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_ARTICLES} (id,title,category,summary,content,cover_image,author,publish_date,read_count,create_time) VALUES (4,'汕头住宿推荐','住宿推荐','从经济型到豪华酒店，满足不同需求','【豪华酒店——品质之选】\\n\\n汕头君华海逸酒店★★★★★\\n· 位置：金砂东路，CBD核心地段\\n· 价格：600-1200元/晚\\n· 亮点：汕头最高规格酒店，海景房可远眺汕头湾，自助早餐品种丰富，泳池健身房一应俱全\\n\\n汕头帝豪酒店★★★★★\\n· 位置：金砂路，毗邻林百欣会展中心\\n· 价格：500-900元/晚\\n· 亮点：老牌五星，服务口碑好，距小公园仅10分钟车程\\n\\n【中档酒店——性价比之选】\\n\\n维也纳酒店（汕头小公园店）\\n· 位置：老城区，步行可达小公园\\n· 价格：250-400元/晚\\n· 亮点：位置绝佳，出门就是骑楼老街，晚上逛吃方便\\n\\n如家商旅（汕头中山路店）\\n· 位置：中山路，近中山公园\\n· 价格：200-350元/晚\\n· 亮点：干净整洁，周边生活配套成熟\\n\\n【特色民宿——文艺之选】\\n\\n1860文化创意园民宿\\n· 位置：老城区，原太古轮船公司仓库改建\\n· 价格：300-500元/晚\\n· 亮点：百年建筑改造，工业风设计，文艺气息浓厚，天台可看老城全景\\n\\n南澳岛海景民宿\\n· 位置：青澳湾沿线\\n· 价格：300-800元/晚（旺季翻倍）\\n· 亮点：推窗见海，步行到沙滩，适合度假慢生活\\n\\n【住宿区域建议】\\n\\n· 想逛老城区吃美食→住金平区（小公园周边）\\n· 想去南澳岛→住后宅镇或青澳湾\\n· 商务出行→住龙湖区CBD\\n· 旺季（国庆/春节）务必提前1-2周预订！','local:article_zhusutuijian','汕头旅游达人','2024-10-28',6850,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_ARTICLES} (id,title,category,summary,content,cover_image,author,publish_date,read_count,create_time) VALUES (5,'南澳岛自驾攻略','旅游攻略','自驾环岛游，发现南澳最美风景','【路线规划】\\n\\n推荐环岛路线（1-2天）：\\n南澳大桥→后宅镇（午餐）→宋井→青澳湾（游泳）→北回归线标志塔→风车山观景台→总兵府→金银岛→黄花山森林公园→返程\\n\\n全程约60公里，建议安排1-2天。如果只有1天，重点游览青澳湾+风车山+北回归线标志塔。\\n\\n【必游景点详解】\\n\\n南澳大桥\\n全长11.08公里，跨海大桥壮观无比，建议上午9点前上桥，光线最佳，海面波光粼粼非常出片。桥上限速80km/h，注意不要停车拍照。\\n\\n青澳湾\\n免费开放，沙滩细腻如粉，海水能见度高。建议下午3-5点游玩，避开正午烈日。沙滩旁有淋浴更衣设施（收费10元）。\\n\\n北回归线标志塔"自然之门"\\n位于青澳湾北回归线广场，造型如一扇打开的大门，夏至日正午阳光会穿过门洞直射地面，非常神奇。免费参观。\\n\\n风车山\\n沿环岛路往山上开约15分钟，48座巨型风车矗立山脊，傍晚时分夕阳+风车+大海的组合是南澳最经典画面。\\n\\n总兵府\\n明清两代南澳总兵的驻地，了解海防历史的好去处。门票20元，参观约40分钟。\\n\\n【美食推荐】\\n\\n后宅镇海鲜大排档：紫菜炒饭、海胆蒸蛋、清蒸石斑鱼，人均80-120元\\n\\n许大姐的菜：南澳网红店，推荐白灼大虾和炒薄壳，人均60元\\n\\n南澳特产：鱿鱼丝、紫菜、干贝，后宅镇沿街有很多店铺可选购\\n\\n【注意事项】\\n\\n1. 南澳大桥通行费往返96元（已取消收费，目前免费通行）\\n2. 岛上加油站较少，建议上岛前加满油\\n3. 夏季注意防晒，岛上紫外线较强\\n4. 台风季节（7-9月）关注天气预报，大风天大桥可能封闭\\n5. 周末和节假日堵车严重，建议错峰出行\\n6. 环岛路弯道多，注意控制车速','local:article_nanaozijia','自驾游达人','2024-10-05',9420,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_ARTICLES} (id,title,category,summary,content,cover_image,author,publish_date,read_count,create_time) VALUES (6,'潮汕美食地图','旅游攻略','按图索骥，跟着手绘地图吃遍汕头11个必吃点位','[IMG:local:article_meishiditu_map]\\n\\n【美食地图总览】\\n\\n上图是汕头本地人绘制的"汕头·吃货暴走地图"，以小公园开埠区为中心，标注了11个最值得打卡的美食点位。从老城区骑楼街巷到金砂路新城区，从海滨路鱼饭到珠江路牛肉火锅，一张图带你吃遍汕头。\\n\\n【① 小公园 | 蚝烙】\\n\\n位置：金平区镇邦路一带\\n推荐：飘香小吃店、西天巷蚝烙\\n金平镇邦路的蚝烙在铁板上滋滋作响，鲜甜海蛎从小吃到大的老味道。外层薯粉煎至金黄酥脆，内里海蛎饱满多汁，蘸上鱼露一口下去满嘴鲜香。30元/份，建议加一份猪血汤25元。营业时间10:00-22:00。\\n\\n【② 龙眼南路 | 甘草水果】\\n\\n位置：龙湖区龙眼南路\\n推荐：多家甘草水果店\\n一盘酸甜芒果的鲜榨冰果，淋上特制甘草汁，清暑透凉！这是潮汕独有的水果吃法——将新鲜水果切块后拌入甘草粉和糖浆，酸、甜、咸、香四味交织。推荐搭配：芒果+杨桃+莲雾+番石榴，15-20元/份。夏天来一份，透心凉！\\n\\n【③ 镇邦路 | 鹅肠】\\n\\n位置：金平区镇邦路\\n推荐：镇邦路卤鹅店\\n自家浓香的卤鹅肠，卤汁浓郁配蒜蓉醋蘸料更绝！鹅肠爽脆弹牙，卤香入味不油腻。除了鹅肠，卤鹅肝（入口即化）、卤鹅掌（胶质满满）也是必点。人均40-60元。\\n\\n【④ 长平路 | 粿条汤】\\n\\n位置：龙湖区长平路\\n推荐：长平路粿条汤店\\n白粿条滑溜溜地泡在牛骨汤里，配炸猪肉、葱花、热腾腾！不早点来了就卖完了！粿条是潮汕人的灵魂主食，米浆蒸制的薄片切条，口感介于河粉和米粉之间。汤底用牛骨慢熬数小时，配上炸猪肉碎、蒜头酥、冬菜末，一碗下去暖到心里。12元/碗。\\n\\n【⑤ 西天巷 | 肠粉】\\n\\n位置：金平区外马路西天巷\\n推荐：西天巷肠粉\\n盒装柔韧的肠粉淋上酱汁，来前要问清真排上队了！汕头肠粉和广式完全不同——皮薄如纸近乎透明，馅料丰富得惊人：鸡蛋、猪肉、虾仁、香菇、豆芽、生菜...浇上特制卤汁（花生酱+芝麻酱+猪油+酱油），8-12元一份，是汕头人最日常的早餐。\\n\\n【⑥ 珠江路 | 潮汕牛肉火锅】\\n\\n位置：龙湖区珠江路\\n推荐：八合里海记、福合埕\\n鲜滚冒泡的铜锅沸腾，九宫格牛肉火锅，雪花牛肉片起筷夹起来！汕头人对牛肉火锅的追求到了极致：现杀现切，从宰牛到上桌不超过4小时。\\n· 吊龙（脊背肉）：嫩滑多汁，涮8秒\\n· 匙柄（肩胛肉）：弹牙有嚼劲，涮10秒\\n· 胸口朥（牛胸油）：入口奶香，涮15秒\\n· 手打牛肉丸：弹牙爆汁，煮3分钟\\n蘸料只用沙茶酱+普宁豆酱，别用芝麻酱！人均80-120元。\\n\\n【⑦ 福合埕一带 | 牛肉丸】\\n\\n位置：金平区福合埕\\n推荐：福合埕牛肉丸店\\nQ弹有嚼劲的牛肉丸饱满多汁，弹跳起来一粒粒都通透有多种料！正宗潮汕牛肉丸分两种：牛肉丸（纯牛肉打制）和牛筋丸（加了牛筋更弹）。咬开时会有"噗嗤"一声爆汁的感觉，汤汁四溢。可以买真空包装带回家，煮面煮汤都绝了。\\n\\n⑧ 老城区 | 粽球\\n\\n位置：金平区外马路老妈宫旁\\n推荐：老妈宫粽球\\n妈妈宫的粽球热气腾腾咸甜双拼糯糯黏黏不早点来了就卖光了！汕头最老的粽球店，甜咸双拼是招牌。咸粽有虾米、香菇、猪肉、蛋黄，甜粽有豆沙、水晶馅，糯米软糯馅料丰富。15元/个，一个就能当一顿饭。加一碗猪杂汤20元管饱。营业时间7:00-20:00，去晚了真的卖完！\\n\\n【⑨ 海滨路 | 鱼饭】\\n\\n位置：金平区海滨路\\n推荐：达濠李仔鱼饭、达濠古城鱼饭摊\\n潮汕特色鱼饭不是饭而是蒸熟的各种海鱼！搭配新鲜蔬菜和辣椒水脆嫩够味。"鱼饭"名字来源是用盐水煮熟的海鱼冷吃，蘸普宁豆酱或辣椒酱。推荐：巴浪鱼饭、那哥鱼饭、迪仔鱼饭。达濠古城内最正宗，也可以买真空包装带回家50-80元/盒。\\n\\n【⑩ 金砂路 | 反沙芋头】\\n\\n位置：龙湖区金砂路\\n推荐：金砂路甜品店、广场周边甜品摊\\n外层包裹晶莹糖霜的芋头块香甜酥脆别错过刚出锅最好吃！反沙芋头是潮汕经典甜品——大块芋头先油炸至外皮金黄，再裹上熬好的糖浆翻炒至糖霜返白。外酥里绵，芋头的香甜和糖霜的甜蜜完美融合。15元/份，趁热吃最佳。\\n\\n【⑪ 广厦一带 | 豆花甜汤】\\n\\n位置：金平区广厦新城\\n推荐：广场豆花甜汤\\n嫩滑豆花配花生姜薯米甜润清香温润的拿捏四季皆宜！豆花嫩滑如布丁，配上姜糖水暖胃又满足。配料丰富：花生、薏米、姜薯（一种类似山药但更脆嫩的根茎）、白果、莲子等。冬天热吃暖身，夏天冰吃解暑。10元/碗。营业时间9:00-23:00。\\n\\n【暴走路线规划】\\n\\n一日吃货路线（步行+骑行）：\\n08:00 西天巷肠粉（早餐）→09:30 小公园逛骑楼+老妈宫粽球（上午茶点）→11:00 镇邦路蚝烙+鹅肠（午餐前奏）→12:00 长平路粿条汤（午餐）→14:00 龙眼南路甘草水果（下午茶）→16:00 海滨路散步+鱼饭（傍晚）→18:00 金砂路反沙芋头（甜品）→19:30 珠江路牛肉火锅（晚餐）→21:00 广厦豆花甜汤（宵夜）\\n\\n全程约8公里，建议租共享电动车代步。一天11种地道潮汕味道全部打卡！\\n\\n【觅食小贴士】\\n\\n1. 潮汕人讲究"鲜"，海鲜和牛肉都是当天采购越早去越新鲜\\n2. 生腌海鲜肠胃不好的朋友慎吃可先少量尝试\\n3. 工夫茶是饭后的标配几乎每家店都会免费提供\\n4. 夜粥文化：潮汕人的深夜食堂晚上10点后才是高潮\\n5. 很多老字号只收现金建议随身带些零钱\\n6. 牛肉火锅涮肉时间很关键：吊龙8秒匙柄10秒胸口朥15秒过老就不好吃了\\n7. 沙茶酱是潮汕火锅的灵魂蘸料别用芝麻酱！\\n8. 周末和节假日热门店铺排队严重建议错峰或提前取号','local:article_meishiditu','美食探店达人','2024-11-10',18360,${now})`)
      console.info('[RdbHelper] articles inserted')
      // 轮播Banner
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_BANNERS} (id,image,title,link_type,link_id) VALUES (1,'local:banner_haibin','汕头·海滨之城','scenic',3)`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_BANNERS} (id,image,title,link_type,link_id) VALUES (2,'local:banner_nanao','南澳岛·碧海蓝天','scenic',3)`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_BANNERS} (id,image,title,link_type,link_id) VALUES (3,'local:banner_meishi','潮汕美食·鲜嫩美味','food',1)`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_BANNERS} (id,image,title,link_type,link_id) VALUES (4,'local:banner_xiaogongyuan','小公园·百年骑楼','scenic',1)`)
      console.info('[RdbHelper] banners inserted')
      // 默认用户
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_USERS} (user_id,user_name,password,nick_name,avatar) VALUES ('1001','admin','123456','汕头旅行者','')`)
      console.info('[RdbHelper] default user inserted')
      // 评论示例数据
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_COMMENTS} (user_id,type,item_id,content,nick_name,create_time) VALUES ('1001','scenic',1,'小公园的骑楼建筑真的很有历史感，值得慢慢逛！','汕头旅行者',${now - 86400000})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_COMMENTS} (user_id,type,item_id,content,nick_name,create_time) VALUES ('1001','scenic',3,'南澳岛的海景太美了，青澳湾的沙滩很干净','汕头旅行者',${now - 172800000})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_COMMENTS} (user_id,type,item_id,content,nick_name,create_time) VALUES ('1001','food',1,'牛肉火锅必吃！手打牛肉丸弹牙爽口','汕头旅行者',${now - 259200000})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_COMMENTS} (user_id,type,item_id,content,nick_name,create_time) VALUES ('1001','food',5,'蚝烙外酥内嫩，配上鱼露绝了','汕头旅行者',${now - 345600000})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_COMMENTS} (user_id,type,item_id,content,nick_name,create_time) VALUES ('1001','scenic',6,'潮汕历史文化博览中心很震撼，建筑本身就值得一看','汕头旅行者',${now - 432000000})`)
      console.info('[RdbHelper] comments inserted')
      // 通知示例数据
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_NOTIFICATIONS} (title,content,type,is_read,create_time) VALUES ('欢迎来到汕头旅游','感谢您使用汕头旅游APP，祝您旅途愉快！','system',0,${now})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_NOTIFICATIONS} (title,content,type,is_read,create_time) VALUES ('南澳岛旅游提示','南澳大桥通行请注意天气情况，大风天气可能限行','tips',0,${now - 86400000})`)
      await this.rdbStore.executeSql(`INSERT INTO ${Constants.TABLE_NOTIFICATIONS} (title,content,type,is_read,create_time) VALUES ('美食推荐更新','新增多家潮汕特色美食店铺，快去看看吧','update',1,${now - 172800000})`)
      console.info('[RdbHelper] notifications inserted')
    } catch (e) {
      console.error('[RdbHelper] initSeedData error: ' + JSON.stringify(e))
    }
  }

  private async getTableCount(tableName: string): Promise<number> {
    if (!this.rdbStore) return 0
    const resultSet = await this.rdbStore.querySql(`SELECT COUNT(*) as cnt FROM ${tableName}`)
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(0)
    }
    resultSet.close()
    return count
  }

  async getScenicList(): Promise<ScenicSpot[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_SCENIC_SPOTS)
    predicates.orderByDesc('rating')
    return await this.queryScenicList(predicates)
  }

  async getHotScenicList(): Promise<ScenicSpot[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_SCENIC_SPOTS)
    predicates.equalTo('is_hot', 1)
    predicates.orderByDesc('rating')
    return await this.queryScenicList(predicates)
  }

  async getScenicDetail(id: number): Promise<ScenicSpot | null> {
    if (!this.rdbStore) return null
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_SCENIC_SPOTS)
    predicates.equalTo('id', id)
    const list = await this.queryScenicList(predicates)
    return list.length > 0 ? list[0] : null
  }

  async searchScenic(keyword: string, category?: string, area?: string): Promise<ScenicSpot[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_SCENIC_SPOTS)
    if (keyword) {
      predicates.beginWrap()
      predicates.like('name', `%${keyword}%`)
      predicates.or()
      predicates.like('description', `%${keyword}%`)
      predicates.endWrap()
    }
    if (category && category !== '全部') {
      predicates.equalTo('category', category)
    }
    if (area && area !== '全部') {
      predicates.equalTo('area', area)
    }
    predicates.orderByDesc('rating')
    return await this.queryScenicList(predicates)
  }

  private async queryScenicList(predicates: relationalStore.RdbPredicates): Promise<ScenicSpot[]> {
    if (!this.rdbStore) return []
    const resultSet = await this.rdbStore.query(predicates)
    const list: ScenicSpot[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          name: resultSet.getString(resultSet.getColumnIndex('name')),
          category: resultSet.getString(resultSet.getColumnIndex('category')),
          area: resultSet.getString(resultSet.getColumnIndex('area')),
          description: resultSet.getString(resultSet.getColumnIndex('description')),
          detail: resultSet.getString(resultSet.getColumnIndex('detail')),
          address: resultSet.getString(resultSet.getColumnIndex('address')),
          openTime: resultSet.getString(resultSet.getColumnIndex('open_time')),
          ticketPrice: resultSet.getString(resultSet.getColumnIndex('ticket_price')),
          rating: resultSet.getDouble(resultSet.getColumnIndex('rating')),
          images: JSON.parse(resultSet.getString(resultSet.getColumnIndex('images'))) as string[],
          videoUrl: resultSet.getString(resultSet.getColumnIndex('video_url')),
          latitude: resultSet.getDouble(resultSet.getColumnIndex('latitude')),
          longitude: resultSet.getDouble(resultSet.getColumnIndex('longitude')),
          isHot: resultSet.getLong(resultSet.getColumnIndex('is_hot')) === 1
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async getFoodList(): Promise<Food[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FOODS)
    predicates.orderByDesc('rating')
    return await this.queryFoodList(predicates)
  }

  async getHotFoodList(): Promise<Food[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FOODS)
    predicates.equalTo('is_hot', 1)
    predicates.orderByDesc('rating')
    return await this.queryFoodList(predicates)
  }

  async getFoodDetail(id: number): Promise<Food | null> {
    if (!this.rdbStore) return null
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FOODS)
    predicates.equalTo('id', id)
    const list = await this.queryFoodList(predicates)
    return list.length > 0 ? list[0] : null
  }

  async searchFood(keyword: string, category?: string): Promise<Food[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FOODS)
    if (keyword) {
      predicates.beginWrap()
      predicates.like('name', `%${keyword}%`)
      predicates.or()
      predicates.like('description', `%${keyword}%`)
      predicates.endWrap()
    }
    if (category && category !== '全部') {
      predicates.equalTo('category', category)
    }
    predicates.orderByDesc('rating')
    return await this.queryFoodList(predicates)
  }

  private async queryFoodList(predicates: relationalStore.RdbPredicates): Promise<Food[]> {
    if (!this.rdbStore) return []
    const resultSet = await this.rdbStore.query(predicates)
    const list: Food[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          name: resultSet.getString(resultSet.getColumnIndex('name')),
          category: resultSet.getString(resultSet.getColumnIndex('category')),
          description: resultSet.getString(resultSet.getColumnIndex('description')),
          detail: resultSet.getString(resultSet.getColumnIndex('detail')),
          shop: resultSet.getString(resultSet.getColumnIndex('shop_name')),
          shopName: resultSet.getString(resultSet.getColumnIndex('shop_name')),
          shopAddress: resultSet.getString(resultSet.getColumnIndex('shop_address')),
          address: resultSet.getString(resultSet.getColumnIndex('address')),
          businessHours: resultSet.getString(resultSet.getColumnIndex('business_hours')),
          avgPrice: resultSet.getString(resultSet.getColumnIndex('avg_price')),
          rating: resultSet.getDouble(resultSet.getColumnIndex('rating')),
          images: JSON.parse(resultSet.getString(resultSet.getColumnIndex('images'))) as string[],
          recommend: JSON.parse(resultSet.getString(resultSet.getColumnIndex('recommend'))) as string[],
          latitude: resultSet.getDouble(resultSet.getColumnIndex('latitude')),
          longitude: resultSet.getDouble(resultSet.getColumnIndex('longitude')),
          isHot: resultSet.getLong(resultSet.getColumnIndex('is_hot')) === 1
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async getArticleList(): Promise<Article[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_ARTICLES)
    predicates.orderByDesc('read_count')
    return await this.queryArticleList(predicates)
  }

  async getArticleDetail(id: number): Promise<Article | null> {
    if (!this.rdbStore) return null
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_ARTICLES)
    predicates.equalTo('id', id)
    const list = await this.queryArticleList(predicates)
    return list.length > 0 ? list[0] : null
  }

  async searchArticle(keyword: string, category?: string): Promise<Article[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_ARTICLES)
    if (keyword) {
      predicates.beginWrap()
      predicates.like('title', `%${keyword}%`)
      predicates.or()
      predicates.like('content', `%${keyword}%`)
      predicates.endWrap()
    }
    if (category && category !== '全部') {
      predicates.equalTo('category', category)
    }
    predicates.orderByDesc('read_count')
    return await this.queryArticleList(predicates)
  }

  private async queryArticleList(predicates: relationalStore.RdbPredicates): Promise<Article[]> {
    if (!this.rdbStore) return []
    const resultSet = await this.rdbStore.query(predicates)
    const list: Article[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          title: resultSet.getString(resultSet.getColumnIndex('title')),
          category: resultSet.getString(resultSet.getColumnIndex('category')),
          summary: resultSet.getString(resultSet.getColumnIndex('summary')),
          content: resultSet.getString(resultSet.getColumnIndex('content')),
          coverImage: resultSet.getString(resultSet.getColumnIndex('cover_image')),
          author: resultSet.getString(resultSet.getColumnIndex('author')),
          publishDate: resultSet.getString(resultSet.getColumnIndex('publish_date')),
          readCount: resultSet.getLong(resultSet.getColumnIndex('read_count'))
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async getBanners(): Promise<BannerItem[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_BANNERS)
    const resultSet = await this.rdbStore.query(predicates)
    const list: BannerItem[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          image: resultSet.getString(resultSet.getColumnIndex('image')),
          title: resultSet.getString(resultSet.getColumnIndex('title')),
          linkType: resultSet.getString(resultSet.getColumnIndex('link_type')),
          linkId: resultSet.getLong(resultSet.getColumnIndex('link_id'))
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async addFavorite(userId: string, type: string, itemId: number, itemName: string, itemImage: string): Promise<number> {
    if (!this.rdbStore) return -1
    const bucket: relationalStore.ValuesBucket = {
      user_id: userId, type: type, item_id: itemId,
      item_name: itemName, item_image: itemImage,
      create_time: Date.now()
    }
    return await this.rdbStore.insert(Constants.TABLE_FAVORITES, bucket)
  }

  async removeFavorite(userId: string, type: string, itemId: number): Promise<number> {
    if (!this.rdbStore) return -1
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FAVORITES)
    predicates.equalTo('user_id', userId)
    predicates.equalTo('type', type)
    predicates.equalTo('item_id', itemId)
    return await this.rdbStore.delete(predicates)
  }

  async isFavorite(userId: string, type: string, itemId: number): Promise<boolean> {
    if (!this.rdbStore) return false
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FAVORITES)
    predicates.equalTo('user_id', userId)
    predicates.equalTo('type', type)
    predicates.equalTo('item_id', itemId)
    const resultSet = await this.rdbStore.query(predicates, ['id'])
    const count = resultSet.rowCount
    resultSet.close()
    return count > 0
  }

  async getFavorites(userId: string, type?: string): Promise<FavoriteItem[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_FAVORITES)
    predicates.equalTo('user_id', userId)
    if (type) {
      predicates.equalTo('type', type)
    }
    predicates.orderByDesc('create_time')
    const resultSet = await this.rdbStore.query(predicates)
    const list: FavoriteItem[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          userId: resultSet.getString(resultSet.getColumnIndex('user_id')),
          itemType: resultSet.getString(resultSet.getColumnIndex('type')),
          itemId: resultSet.getLong(resultSet.getColumnIndex('item_id')),
          itemName: resultSet.getString(resultSet.getColumnIndex('item_name')),
          itemImage: resultSet.getString(resultSet.getColumnIndex('item_image')),
          createTime: resultSet.getLong(resultSet.getColumnIndex('create_time')).toString()
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async getFavoriteCount(userId: string): Promise<number> {
    if (!this.rdbStore) return 0
    const resultSet = await this.rdbStore.querySql(
      `SELECT COUNT(*) as cnt FROM ${Constants.TABLE_FAVORITES} WHERE user_id = '${userId}'`
    )
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(0)
    }
    resultSet.close()
    return count
  }

  async addHistory(userId: string, type: string, itemId: number, itemName: string, itemImage: string): Promise<void> {
    if (!this.rdbStore) return
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_HISTORY)
    predicates.equalTo('user_id', userId)
    predicates.equalTo('type', type)
    predicates.equalTo('item_id', itemId)
    const existing = await this.rdbStore.query(predicates, ['id'])
    if (existing.rowCount > 0) {
      existing.goToFirstRow()
      const rowId = existing.getLong(0)
      existing.close()
      const bucket: relationalStore.ValuesBucket = { view_time: Date.now() }
      const updatePred = new relationalStore.RdbPredicates(Constants.TABLE_HISTORY)
      updatePred.equalTo('id', rowId)
      await this.rdbStore.update(bucket, updatePred)
    } else {
      existing.close()
      const bucket: relationalStore.ValuesBucket = {
        user_id: userId, type: type, item_id: itemId,
        item_name: itemName, item_image: itemImage,
        view_time: Date.now()
      }
      await this.rdbStore.insert(Constants.TABLE_HISTORY, bucket)
    }
    await this.trimHistory(userId)
  }

  private async trimHistory(userId: string): Promise<void> {
    if (!this.rdbStore) return
    try {
      const count = await this.getTableCount(Constants.TABLE_HISTORY)
      if (count <= Constants.MAX_HISTORY_COUNT) return
      await this.rdbStore.executeSql(
        `DELETE FROM ${Constants.TABLE_HISTORY} WHERE user_id = '${userId}' AND id NOT IN (SELECT id FROM ${Constants.TABLE_HISTORY} WHERE user_id = '${userId}' ORDER BY view_time DESC LIMIT ${Constants.MAX_HISTORY_COUNT})`
      )
    } catch (e) {
      console.error('[RdbHelper] trimHistory error: ' + JSON.stringify(e))
    }
  }

  async getHistoryList(userId: string): Promise<FavoriteItem[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_HISTORY)
    predicates.equalTo('user_id', userId)
    predicates.orderByDesc('view_time')
    predicates.limitAs(Constants.PAGE_SIZE)
    const resultSet = await this.rdbStore.query(predicates)
    const list: FavoriteItem[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          userId: resultSet.getString(resultSet.getColumnIndex('user_id')),
          itemType: resultSet.getString(resultSet.getColumnIndex('type')),
          itemId: resultSet.getLong(resultSet.getColumnIndex('item_id')),
          itemName: resultSet.getString(resultSet.getColumnIndex('item_name')),
          itemImage: resultSet.getString(resultSet.getColumnIndex('item_image')),
          createTime: resultSet.getLong(resultSet.getColumnIndex('view_time')).toString()
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async getHistoryCount(userId: string): Promise<number> {
    if (!this.rdbStore) return 0
    const resultSet = await this.rdbStore.querySql(
      `SELECT COUNT(*) as cnt FROM ${Constants.TABLE_HISTORY} WHERE user_id = '${userId}'`
    )
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(0)
    }
    resultSet.close()
    return count
  }

  async clearHistory(userId: string): Promise<void> {
    if (!this.rdbStore) return
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_HISTORY)
    predicates.equalTo('user_id', userId)
    await this.rdbStore.delete(predicates)
  }

  async registerUser(userId: string, userName: string, password: string, nickName: string): Promise<boolean> {
    if (!this.rdbStore) return false
    const bucket: relationalStore.ValuesBucket = {
      user_id: userId, user_name: userName, password: password,
      nick_name: nickName, avatar: ''
    }
    try {
      const rowId = await this.rdbStore.insert(Constants.TABLE_USERS, bucket)
      return rowId > 0
    } catch (e) {
      return false
    }
  }

  async loginUser(userName: string, password: string): Promise<string | null> {
    if (!this.rdbStore) return null
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    predicates.equalTo('user_name', userName)
    predicates.equalTo('password', password)
    const resultSet = await this.rdbStore.query(predicates, ['user_id', 'nick_name'])
    if (resultSet.rowCount > 0) {
      resultSet.goToFirstRow()
      const userId = resultSet.getString(resultSet.getColumnIndex('user_id'))
      resultSet.close()
      return userId
    }
    resultSet.close()
    return null
  }

  async getUserNickName(userId: string): Promise<string> {
    if (!this.rdbStore) return '游客'
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    predicates.equalTo('user_id', userId)
    const resultSet = await this.rdbStore.query(predicates, ['nick_name'])
    if (resultSet.rowCount > 0) {
      resultSet.goToFirstRow()
      const nickName = resultSet.getString(resultSet.getColumnIndex('nick_name'))
      resultSet.close()
      return nickName
    }
    resultSet.close()
    return '游客'
  }

  async changePassword(userId: string, oldPassword: string, newPassword: string): Promise<boolean> {
    if (!this.rdbStore) return false
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    predicates.equalTo('user_id', userId)
    predicates.equalTo('password', oldPassword)
    const resultSet = await this.rdbStore.query(predicates, ['id'])
    if (resultSet.rowCount === 0) {
      resultSet.close()
      return false
    }
    resultSet.close()
    const bucket: relationalStore.ValuesBucket = { password: newPassword }
    const updatePred = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    updatePred.equalTo('user_id', userId)
    const rows = await this.rdbStore.update(bucket, updatePred)
    return rows > 0
  }

  async changeNickName(userId: string, newNickName: string): Promise<boolean> {
    if (!this.rdbStore) return false
    const bucket: relationalStore.ValuesBucket = { nick_name: newNickName }
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    predicates.equalTo('user_id', userId)
    const rows = await this.rdbStore.update(bucket, predicates)
    return rows > 0
  }

  async getUserAvatar(userId: string): Promise<string> {
    if (!this.rdbStore) return ''
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    predicates.equalTo('user_id', userId)
    const resultSet = await this.rdbStore.query(predicates, ['avatar'])
    if (resultSet.rowCount > 0) {
      resultSet.goToFirstRow()
      const avatar = resultSet.getString(resultSet.getColumnIndex('avatar'))
      resultSet.close()
      return avatar
    }
    resultSet.close()
    return ''
  }

  async updateUserAvatar(userId: string, avatarPath: string): Promise<boolean> {
    if (!this.rdbStore) return false
    const bucket: relationalStore.ValuesBucket = { avatar: avatarPath }
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_USERS)
    predicates.equalTo('user_id', userId)
    const rows = await this.rdbStore.update(bucket, predicates)
    return rows > 0
  }

  async getWeather(): Promise<WeatherInfo> {
    return {
      temp: '26°C', description: '多云', humidity: '75%',
      windDir: '东南风', windSpeed: '12km/h', icon: '116'
    }
  }

  async getComments(type: string, itemId: number): Promise<Comment[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_COMMENTS)
    predicates.equalTo('type', type)
    predicates.equalTo('item_id', itemId)
    predicates.orderByDesc('create_time')
    const resultSet = await this.rdbStore.query(predicates)
    const list: Comment[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          userId: resultSet.getString(resultSet.getColumnIndex('user_id')),
          itemType: resultSet.getString(resultSet.getColumnIndex('type')),
          itemId: resultSet.getLong(resultSet.getColumnIndex('item_id')),
          content: resultSet.getString(resultSet.getColumnIndex('content')),
          nickName: resultSet.getString(resultSet.getColumnIndex('nick_name')),
          createTime: resultSet.getLong(resultSet.getColumnIndex('create_time')).toString()
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async addComment(userId: string, type: string, itemId: number, content: string, nickName: string): Promise<boolean> {
    if (!this.rdbStore) return false
    const bucket: relationalStore.ValuesBucket = {
      user_id: userId, type: type, item_id: itemId,
      content: content, nick_name: nickName,
      create_time: Date.now()
    }
    try {
      const rowId = await this.rdbStore.insert(Constants.TABLE_COMMENTS, bucket)
      return rowId > 0
    } catch (e) {
      return false
    }
  }

  async getCommentCount(type: string, itemId: number): Promise<number> {
    if (!this.rdbStore) return 0
    const resultSet = await this.rdbStore.querySql(
      `SELECT COUNT(*) as cnt FROM ${Constants.TABLE_COMMENTS} WHERE type = '${type}' AND item_id = ${itemId}`
    )
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(0)
    }
    resultSet.close()
    return count
  }

  async getNotifications(): Promise<NotificationItem[]> {
    if (!this.rdbStore) return []
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_NOTIFICATIONS)
    predicates.orderByDesc('create_time')
    const resultSet = await this.rdbStore.query(predicates)
    const list: NotificationItem[] = []
    if (resultSet.rowCount > 0 && resultSet.goToFirstRow()) {
      while (true) {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          title: resultSet.getString(resultSet.getColumnIndex('title')),
          content: resultSet.getString(resultSet.getColumnIndex('content')),
          type: resultSet.getString(resultSet.getColumnIndex('type')),
          isRead: resultSet.getLong(resultSet.getColumnIndex('is_read')) === 1,
          createTime: resultSet.getLong(resultSet.getColumnIndex('create_time')).toString()
        })
        if (!resultSet.goToNextRow()) break
      }
    }
    resultSet.close()
    return list
  }

  async getUnreadNotificationCount(): Promise<number> {
    if (!this.rdbStore) return 0
    const resultSet = await this.rdbStore.querySql(
      `SELECT COUNT(*) as cnt FROM ${Constants.TABLE_NOTIFICATIONS} WHERE is_read = 0`
    )
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(0)
    }
    resultSet.close()
    return count
  }

  async markNotificationRead(id: number): Promise<void> {
    if (!this.rdbStore) return
    const bucket: relationalStore.ValuesBucket = { is_read: 1 }
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_NOTIFICATIONS)
    predicates.equalTo('id', id)
    await this.rdbStore.update(bucket, predicates)
  }

  async markAllNotificationsRead(): Promise<void> {
    if (!this.rdbStore) return
    const bucket: relationalStore.ValuesBucket = { is_read: 1 }
    const predicates = new relationalStore.RdbPredicates(Constants.TABLE_NOTIFICATIONS)
    predicates.equalTo('is_read', 0)
    await this.rdbStore.update(bucket, predicates)
  }
}
