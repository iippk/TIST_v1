import { AppColors, AppSizes, DarkColors, GlassColors, GlassColorsDark } from '../common/Theme'
import { Constants } from '../common/Constants'
import { DeviceUtil } from '../utils/DeviceUtil'

export interface DockItemData {
  symbol: Resource
  symbolActive: Resource
  label: string
}

@Component
export struct FloatingDock {
  @Prop items: DockItemData[] = []
  @Prop currentIndex: number = 0
  @Prop scrollOpacity: number = 1.0
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State tabScale: number[] = [1, 1, 1, 1]
  onTabChange?: (index: number) => void

  aboutToAppear() {
    this.tabScale = this.items.map(() => 1)
  }

  build() {
    Row() {
      ForEach(this.items, (item: DockItemData, index?: number) => {
        Column() {
          SymbolGlyph(this.currentIndex === (index ?? 0) ? item.symbolActive : item.symbol)
            .fontSize(22)
            .fontColor([this.currentIndex === (index ?? 0) ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)])
            .scale({ x: this.tabScale[index ?? 0], y: this.tabScale[index ?? 0] })
          Text(item.label)
            .fontSize(10)
            .fontColor(this.currentIndex === (index ?? 0) ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT))
            .fontWeight(this.currentIndex === (index ?? 0) ? FontWeight.Medium : FontWeight.Normal)
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .borderRadius(Constants.DOCK_RADIUS / 2)
        .onClick(() => {
          const idx = index ?? 0
          this.tabScale[idx] = 0.85
          setTimeout(() => {
            animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
              this.tabScale[idx] = 1
            })
          }, 60)
          if (this.onTabChange) {
            this.onTabChange(idx)
          }
        })
      })
    }
    .width((DeviceUtil.isWideScreen() ? Constants.DOCK_WIDTH_RATIO_TABLET : Constants.DOCK_WIDTH_RATIO) * 100 + '%')
    .height(Constants.DOCK_HEIGHT)
    .backgroundColor(this.isDarkMode ? GlassColorsDark.DOCK_BG : GlassColors.DOCK_BG)
    .borderRadius(Constants.DOCK_RADIUS)
    .backgroundBlurStyle(BlurStyle.Thin)
    .border({ width: 0.5, color: GlassColors.GLASS_BORDER })
    .shadow({ radius: 24, color: '#1A000000', offsetX: 0, offsetY: 8 })
    .opacity(this.scrollOpacity)
    .margin({ bottom: Constants.DOCK_BOTTOM_MARGIN })
    .justifyContent(FlexAlign.SpaceAround)
    .alignItems(VerticalAlign.Center)
  }
}
