import { geoLocationManager } from '@kit.LocationKit'
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { http } from '@kit.NetworkKit'
import { promptAction } from '@kit.ArkUI'

export interface LocationInfo {
  latitude: number
  longitude: number
  cityName: string
  districtName: string
}

interface Coords {
  lat: number
  lng: number
}

interface GeoInfo {
  city: string
  district: string
}

interface IpWhoisResponse {
  success: boolean
  city: string
  region: string
  latitude: number
  longitude: number
}

interface NominatimAddress {
  city: string
  county: string
  state: string
  province: string
  suburb: string
  city_district: string
  town: string
  village: string
}

interface NominatimResponse {
  address: NominatimAddress
}

const DEFAULT_LOCATION: LocationInfo = {
  latitude: 23.35,
  longitude: 116.68,
  cityName: '汕头市',
  districtName: ''
}

const DEFAULT_COORDS: Coords = {
  lat: DEFAULT_LOCATION.latitude,
  lng: DEFAULT_LOCATION.longitude
}

const EMPTY_GEO: GeoInfo = {
  city: '',
  district: ''
}

/**
 * 定位工具类（华为鸿蒙原生版）
 *
 * 定位策略（优先IP定位，更可靠）：
 * 1. IP定位（ipwhois.app HTTPS免费API）→ 不需要权限，任何设备都能用
 * 2. GPS定位（华为定位服务SDK）→ 精确但平板可能不支持
 * 3. 默认位置（汕头市）→ 最后兜底
 *
 * 优先IP定位的原因：
 * - 不需要定位权限
 * - 不需要GPS模块
 * - 不需要打开定位开关
 * - 使用HTTPS（鸿蒙安全策略不拦截）
 * - 只要能上网就能用
 */
export class LocationUtil {
  private static instance: LocationUtil
  private cachedLocation: LocationInfo | null = null
  private static abilityContext: common.UIAbilityContext | null = null

  static getInstance(): LocationUtil {
    if (!LocationUtil.instance) {
      LocationUtil.instance = new LocationUtil()
    }
    return LocationUtil.instance
  }

  static setAbilityContext(context: common.UIAbilityContext): void {
    LocationUtil.abilityContext = context
    console.info('[LocationUtil] abilityContext已设置')
  }

  /**
   * 获取当前位置（带缓存、多级降级）
   * 优先IP定位（更可靠），GPS作为备选
   */
  async getCurrentLocation(): Promise<LocationInfo> {
    if (this.cachedLocation) {
      return this.cachedLocation
    }

    // 方案1：IP定位（最可靠，不需要权限和GPS模块，使用HTTPS）
    const ipResult = await this.tryIpLocation()
    if (ipResult) {
      this.cachedLocation = ipResult
      return ipResult
    }

    // 方案2：GPS定位
    const gpsResult = await this.tryGpsLocation()
    if (gpsResult) {
      this.cachedLocation = gpsResult
      return gpsResult
    }

    // 方案3：默认位置
    console.warn('[LocationUtil] IP和GPS定位均失败，使用默认位置')
    return DEFAULT_LOCATION
  }

  /**
   * 方案1：IP定位（不需要权限，不需要GPS模块，使用HTTPS）
   * 使用 ipwhois.app 免费API，支持HTTPS和中文
   *
   * 之前用 ip-api.com 是HTTP被鸿蒙安全策略拦截
   * ipwhois.app 支持HTTPS，不会被拦截
   */
  private async tryIpLocation(): Promise<LocationInfo | null> {
    try {
      const url = 'https://ipwhois.app/json/?lang=zh-CN'

      const httpRequest = http.createHttp()
      try {
        const response = await Promise.race([
          httpRequest.request(url, {
            method: http.RequestMethod.GET,
            connectTimeout: 6000,
            readTimeout: 6000
          }),
          new Promise<http.HttpResponse>((_, reject) => {
            setTimeout(() => {
              reject(new Error('IP定位超时'))
            }, 8000)
          })
        ])

        if (response.responseCode === 200 && response.result) {
          const data: IpWhoisResponse = JSON.parse(response.result.toString()) as IpWhoisResponse
          if (data.success && data.city) {
            const result: LocationInfo = {
              latitude: data.latitude,
              longitude: data.longitude,
              cityName: data.city,
              districtName: data.region || ''
            }
            console.info(`[LocationUtil] IP定位成功: ${result.cityName} (${data.latitude}, ${data.longitude})`)
            return result
          }
        }
        return null
      } finally {
        httpRequest.destroy()
      }
    } catch (e) {
      console.info('[LocationUtil] IP定位失败: ' + JSON.stringify(e))
      return null
    }
  }

  /**
   * 方案2：GPS定位（需要权限和GPS模块）
   */
  private async tryGpsLocation(): Promise<LocationInfo | null> {
    const abilityContext = this.getAbilityContext()
    if (!abilityContext) {
      return null
    }

    try {
      const hasPermission = await this.requestLocationPermission(abilityContext)
      if (!hasPermission) {
        return null
      }

      try {
        const locationEnabled = geoLocationManager.isLocationEnabled()
        if (!locationEnabled) {
          return null
        }
      } catch (e) {
        // ignore
      }

      const coords: Coords = await this.fetchLocationWithRetry()

      if (coords.lat === DEFAULT_COORDS.lat && coords.lng === DEFAULT_COORDS.lng) {
        return null
      }

      const geoInfo: GeoInfo = await this.reverseGeocode(coords.lat, coords.lng)

      const result: LocationInfo = {
        latitude: coords.lat,
        longitude: coords.lng,
        cityName: geoInfo.city || DEFAULT_LOCATION.cityName,
        districtName: geoInfo.district
      }

      console.info(`[LocationUtil] GPS定位成功: ${result.cityName} (${coords.lat}, ${coords.lng})`)
      return result
    } catch (e) {
      console.info('[LocationUtil] GPS定位失败: ' + JSON.stringify(e))
      return null
    }
  }

  /**
   * 获取UIAbilityContext
   */
  private getAbilityContext(): common.UIAbilityContext | null {
    if (LocationUtil.abilityContext) {
      return LocationUtil.abilityContext
    }
    try {
      const ctx = AppStorage.get<common.UIAbilityContext>('abilityContext')
      if (ctx) {
        LocationUtil.abilityContext = ctx
        return ctx
      }
    } catch (e) {
      // ignore
    }
    return null
  }

  /**
   * 请求定位权限
   */
  private async requestLocationPermission(abilityContext: common.UIAbilityContext): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager()

      const approxStatus = await atManager.checkAccessToken(
        abilityContext.applicationInfo.accessTokenId,
        'ohos.permission.APPROXIMATELY_LOCATION'
      )

      if (approxStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        const exactStatus = await atManager.checkAccessToken(
          abilityContext.applicationInfo.accessTokenId,
          'ohos.permission.LOCATION'
        )
        if (exactStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
          return true
        }
      }

      const permissions: Permissions[] = [
        'ohos.permission.APPROXIMATELY_LOCATION',
        'ohos.permission.LOCATION'
      ]
      const result = await atManager.requestPermissionsFromUser(abilityContext, permissions)

      let allGranted = true
      for (let i = 0; i < result.authResults.length; i++) {
        if (result.authResults[i] !== 0) {
          allGranted = false
          break
        }
      }
      return allGranted
    } catch (e) {
      return false
    }
  }

  /**
   * GPS定位（带重试）
   */
  private async fetchLocationWithRetry(): Promise<Coords> {
    try {
      const coords = await Promise.race([
        this.fetchLocation(geoLocationManager.LocationRequestPriority.ACCURACY,
          geoLocationManager.LocationRequestScenario.NAVIGATION),
        new Promise<Coords>((resolve) => {
          setTimeout(() => resolve(DEFAULT_COORDS), 15000)
        })
      ])
      if (coords.lat !== DEFAULT_COORDS.lat || coords.lng !== DEFAULT_COORDS.lng) {
        return coords
      }
    } catch (e) {
      // 高精度失败
    }

    try {
      const coords = await Promise.race([
        this.fetchLocation(geoLocationManager.LocationRequestPriority.FIRST_FIX,
          geoLocationManager.LocationRequestScenario.UNSET),
        new Promise<Coords>((resolve) => {
          setTimeout(() => resolve(DEFAULT_COORDS), 10000)
        })
      ])
      return coords
    } catch (e) {
      return DEFAULT_COORDS
    }
  }

  /**
   * 调用华为定位服务SDK
   */
  private fetchLocation(priority: geoLocationManager.LocationRequestPriority,
                        scenario: geoLocationManager.LocationRequestScenario): Promise<Coords> {
    return new Promise((resolve, reject) => {
      const requestInfo: geoLocationManager.CurrentLocationRequest = {
        priority: priority,
        scenario: scenario,
        maxAccuracy: 100
      }

      geoLocationManager.getCurrentLocation(requestInfo,
        (err: BusinessError, location: geoLocationManager.Location) => {
          if (err) {
            reject(err)
            return
          }
          resolve({ lat: location.latitude, lng: location.longitude })
        })
    })
  }

  /**
   * 逆地理编码
   */
  private async reverseGeocode(lat: number, lng: number): Promise<GeoInfo> {
    try {
      const url = `https://nominatim.openstreetmap.org/reverse?format=json&lat=${lat}&lon=${lng}&zoom=12&accept-language=zh-CN`
      const httpRequest = http.createHttp()
      try {
        const response = await httpRequest.request(url, {
          method: http.RequestMethod.GET,
          connectTimeout: 8000,
          readTimeout: 8000,
          header: { 'User-Agent': 'ShantouTourApp/1.0' }
        })

        if (response.responseCode === 200 && response.result) {
          const data: NominatimResponse = JSON.parse(response.result.toString()) as NominatimResponse
          if (data.address) {
            const addr = data.address
            const city = addr.city || addr.county || addr.state || addr.province || ''
            const district = addr.suburb || addr.city_district || addr.town || addr.village || ''
            return { city, district }
          }
        }
        return EMPTY_GEO
      } finally {
        httpRequest.destroy()
      }
    } catch (e) {
      return EMPTY_GEO
    }
  }

  /**
   * 清除缓存位置（用于刷新）
   */
  clearCache(): void {
    this.cachedLocation = null
  }
}
