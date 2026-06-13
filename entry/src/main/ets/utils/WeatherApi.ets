import { http } from '@kit.NetworkKit'
import { WeatherInfo } from '../model/Common'
import { RdbHelper } from './RdbHelper'

// 默认坐标（汕头）
const DEFAULT_LAT = 23.35
const DEFAULT_LON = 116.68

// WMO天气代码 -> 中文描述映射
const WEATHER_CODE_MAP: Record<number, string> = {
  0: '晴',
  1: '晴间多云',
  2: '多云',
  3: '阴天',
  45: '雾',
  48: '雾凇',
  51: '小毛毛雨',
  53: '毛毛雨',
  55: '大毛毛雨',
  56: '冻毛毛雨',
  57: '大冻毛毛雨',
  61: '小雨',
  63: '中雨',
  65: '大雨',
  66: '冻雨',
  67: '大冻雨',
  71: '小雪',
  73: '中雪',
  75: '大雪',
  77: '雪粒',
  80: '阵雨',
  81: '中阵雨',
  82: '大阵雨',
  85: '阵雪',
  86: '大阵雪',
  95: '雷暴',
  96: '雷暴伴冰雹',
  99: '强雷暴伴冰雹'
}

export class WeatherApi {
  private static instance: WeatherApi
  private rdbHelper: RdbHelper = RdbHelper.getInstance()

  static getInstance(): WeatherApi {
    if (!WeatherApi.instance) {
      WeatherApi.instance = new WeatherApi()
    }
    return WeatherApi.instance
  }

  /**
   * 获取实时天气（优先网络，失败则降级到本地数据库）
   * @param latitude 纬度（可选，默认汕头）
   * @param longitude 经度（可选，默认汕头）
   */
  async getWeather(latitude?: number, longitude?: number): Promise<WeatherInfo> {
    const lat = latitude ?? DEFAULT_LAT
    const lon = longitude ?? DEFAULT_LON
    try {
      const data = await this.fetchFromApi(lat, lon)
      return this.parseWeatherData(data)
    } catch (e) {
      console.error('[WeatherApi] 网络请求失败，使用本地数据:', e)
      return await this.rdbHelper.getWeather()
    }
  }

  /**
   * 调用Open-Meteo免费天气API
   * 无需API Key，支持HTTPS
   */
  private async fetchFromApi(latitude: number, longitude: number): Promise<object> {
    const url = `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,wind_direction_10m&timezone=Asia%2FShanghai`

    const httpRequest = http.createHttp()
    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 8000,
        readTimeout: 8000,
        header: {
          'Content-Type': 'application/json'
        }
      })

      if (response.responseCode === 200 && response.result) {
        const result: Record<string, Object> = JSON.parse(response.result.toString()) as Record<string, Object>
        console.info('[WeatherApi] 天气数据获取成功')
        return result
      } else {
        throw new Error(`HTTP ${response.responseCode}`)
      }
    } finally {
      httpRequest.destroy()
    }
  }

  /**
   * 解析API返回的JSON为WeatherInfo
   */
  private parseWeatherData(data: object): WeatherInfo {
    const current = (data as Record<string, Object>)['current'] as Record<string, number>
    if (!current) {
      throw new Error('数据格式异常')
    }

    const temp = Math.round(current['temperature_2m'])
    const humidity = current['relative_humidity_2m']
    const weatherCode = current['weather_code']
    const windSpeed = current['wind_speed_10m']

    // 风向角度转中文
    const windDir = this.windDirectionToText(current['wind_direction_10m'])

    // 天气代码转中文描述
    const description = WEATHER_CODE_MAP[weatherCode] || '未知'

    return {
      temp: `${temp}°C`,
      description: description,
      humidity: `${humidity}%`,
      windDir: windDir,
      windSpeed: `${Math.round(windSpeed)}km/h`
    } as WeatherInfo
  }

  /**
   * 风向角度(0-360) -> 中文方位
   */
  private windDirectionToText(degrees: number): string {
    const dirs = ['北风', '东北风', '东风', '东南风', '南风', '西南风', '西风', '西北风']
    const index = Math.round(degrees / 45) % 8
    return dirs[index]
  }
}
