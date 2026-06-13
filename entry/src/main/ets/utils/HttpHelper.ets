import { ScenicSpot } from '../model/ScenicSpot'
import { Food } from '../model/Food'
import { Article } from '../model/Article'
import { BannerItem, WeatherInfo } from '../model/Common'
import { RdbHelper } from './RdbHelper'
import { WeatherApi } from './WeatherApi'

export class HttpHelper {
  private static instance: HttpHelper
  private rdbHelper: RdbHelper = RdbHelper.getInstance()

  static getInstance(): HttpHelper {
    if (!HttpHelper.instance) {
      HttpHelper.instance = new HttpHelper()
    }
    return HttpHelper.instance
  }

  async getScenicList(): Promise<ScenicSpot[]> {
    return await this.rdbHelper.getScenicList()
  }

  async getScenicDetail(id: number): Promise<ScenicSpot | null> {
    return await this.rdbHelper.getScenicDetail(id)
  }

  async getFoodList(): Promise<Food[]> {
    return await this.rdbHelper.getFoodList()
  }

  async getFoodDetail(id: number): Promise<Food | null> {
    return await this.rdbHelper.getFoodDetail(id)
  }

  async getArticleList(): Promise<Article[]> {
    return await this.rdbHelper.getArticleList()
  }

  async getArticleDetail(id: number): Promise<Article | null> {
    return await this.rdbHelper.getArticleDetail(id)
  }

  async getBanners(): Promise<BannerItem[]> {
    return await this.rdbHelper.getBanners()
  }

  async getWeather(latitude?: number, longitude?: number): Promise<WeatherInfo> {
    // 通过Open-Meteo API获取当前位置实时天气（网络请求）
    // 网络不可用时自动降级到本地数据库
    return await WeatherApi.getInstance().getWeather(latitude, longitude)
  }
}
