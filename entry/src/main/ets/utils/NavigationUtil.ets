import { common, Want } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'

/**
 * 导航工具类（华为鸿蒙版）
 *
 * 使用华为官方 startAbilityByType API 拉起导航类应用
 * 这是鸿蒙官方推荐的拉起第三方地图APP的方式
 *
 * 官方文档：
 * https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/start-navigation-apps-V5
 *
 * 支持三种场景：
 * - sceneType: 1 → 路线规划（显示目的地名称+路线）
 * - sceneType: 2 → 导航
 * - sceneType: 3 → 位置搜索
 *
 * 系统会自动弹出导航应用选择面板（高德、花瓣地图等）
 * 如果只安装了一个导航APP，直接打开
 */
export class NavigationUtil {

  /**
   * 打开导航（路线规划模式，显示目的地名称）
   */
  static async navigate(name: string, latitude?: number,
                        longitude?: number, address?: string): Promise<void> {
    if (!name) {
      promptAction.showToast({ message: '暂无位置信息', duration: 2000 })
      return
    }

    const abilityContext = NavigationUtil.getAbilityContext()
    if (!abilityContext) {
      promptAction.showToast({ message: '无法打开导航', duration: 2000 })
      return
    }

    try {
      if (latitude !== undefined && longitude !== undefined && latitude !== 0 && longitude !== 0) {
        // 有经纬度：路线规划模式（sceneType=1），显示目的地名称
        const wantParam: Record<string, Object> = {}
        wantParam['sceneType'] = 1
        wantParam['destinationLatitude'] = latitude
        wantParam['destinationLongitude'] = longitude
        wantParam['destinationName'] = name
        wantParam['vehicleType'] = 3

        const abilityStartCallback: common.AbilityStartCallback = {
          onError: (code: number, name: string, message: string) => {
            console.error(`[NavigationUtil] startAbilityByType错误: code=${code}, name=${name}, message=${message}`)
            // 降级到网页版
            NavigationUtil.openAmapWeb(abilityContext, name, latitude, longitude, address)
          },
          onResult: (result: common.AbilityResult) => {
            console.info(`[NavigationUtil] startAbilityByType结果: ${JSON.stringify(result)}`)
          }
        }

        // 华为官方API：拉起导航类应用面板
        await abilityContext.startAbilityByType('navigation', wantParam, abilityStartCallback)
        console.info('[NavigationUtil] 导航面板拉起成功')
      } else {
        // 无经纬度：位置搜索模式（sceneType=3）
        const wantParam: Record<string, Object> = {}
        wantParam['sceneType'] = 3
        wantParam['destinationName'] = address ? `${name} ${address}` : name

        const abilityStartCallback: common.AbilityStartCallback = {
          onError: (code: number, name: string, message: string) => {
            console.error(`[NavigationUtil] startAbilityByType错误: code=${code}, name=${name}, message=${message}`)
            NavigationUtil.openAmapWeb(abilityContext, name, latitude, longitude, address)
          },
          onResult: (result: common.AbilityResult) => {
            console.info(`[NavigationUtil] startAbilityByType结果: ${JSON.stringify(result)}`)
          }
        }

        await abilityContext.startAbilityByType('navigation', wantParam, abilityStartCallback)
        console.info('[NavigationUtil] 位置搜索面板拉起成功')
      }
    } catch (e) {
      console.error('[NavigationUtil] startAbilityByType异常:', JSON.stringify(e))
      // 降级到网页版
      NavigationUtil.openAmapWeb(abilityContext, name, latitude, longitude, address)
    }
  }

  /**
   * 降级方案：高德网页版
   */
  private static async openAmapWeb(context: common.UIAbilityContext,
                                    name: string,
                                    latitude?: number,
                                    longitude?: number,
                                    address?: string): Promise<void> {
    try {
      let uri: string
      if (latitude !== undefined && longitude !== undefined && latitude !== 0 && longitude !== 0) {
        uri = `https://uri.amap.com/navigation?to=${longitude},${latitude},${encodeURIComponent(name)}&mode=bus&callnative=1`
      } else {
        const keyword = address ? `${name} ${address}` : name
        uri = `https://uri.amap.com/search?keyword=${encodeURIComponent(keyword)}&callnative=1`
      }

      const want: Want = {
        action: 'ohos.want.action.viewData',
        uri: uri
      }
      await context.startAbility(want)
    } catch (e) {
      console.error('[NavigationUtil] 网页版也失败:', JSON.stringify(e))
      promptAction.showToast({ message: '无法打开导航', duration: 3000 })
    }
  }

  private static getAbilityContext(): common.UIAbilityContext | null {
    try {
      const ctx = AppStorage.get<common.UIAbilityContext>('abilityContext')
      return ctx || null
    } catch (e) {
      return null
    }
  }

  static getDistance(lat1: number, lng1: number, lat2: number, lng2: number): number {
    const R = 6371000
    const dLat = (lat2 - lat1) * Math.PI / 180
    const dLng = (lng2 - lng1) * Math.PI / 180
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
      Math.sin(dLng / 2) * Math.sin(dLng / 2)
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
    return R * c
  }

  static formatDistance(meters: number): string {
    if (meters < 1000) {
      return `${Math.round(meters)}m`
    } else {
      return `${(meters / 1000).toFixed(1)}km`
    }
  }
}
