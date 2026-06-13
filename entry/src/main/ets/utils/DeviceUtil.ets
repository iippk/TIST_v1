import { deviceInfo } from '@kit.BasicServicesKit'
import { display } from '@kit.ArkUI'

export class DeviceUtil {
  static readonly SDK_VERSION: number = Number(deviceInfo.sdkApiVersion) || 0
  static readonly IS_API23: boolean = DeviceUtil.SDK_VERSION >= 23

  /** 大屏宽度阈值（px），超过此值才使用窄导航栏 */
  static readonly WIDE_SCREEN_THRESHOLD: number = 1200

  /** 当前是否为大屏（平板全屏） */
  static isWideScreen(): boolean {
    return display.getDefaultDisplaySync().width > DeviceUtil.WIDE_SCREEN_THRESHOLD
  }

  /** 是否为平板设备 */
  static isTablet(): boolean {
    const deviceType = deviceInfo.deviceType
    return deviceType === 'tablet'
  }

  static getSafeAreaBottom(): number {
    return 34
  }
}
