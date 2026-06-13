import { router } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'

@Component
export struct BackButton {
  @Prop lightMode: boolean = false
  @StorageLink('isDarkMode') isDarkMode: boolean = false

  build() {
    Stack() {
      Column()
        .width(AppSizes.BACK_BUTTON_SIZE)
        .height(AppSizes.BACK_BUTTON_SIZE)
        .borderRadius(AppSizes.BACK_BUTTON_SIZE / 2)
        .backgroundColor(this.lightMode ? '#33000000' : (this.isDarkMode ? '#1AE8E8E8' : '#0D000000'))

      Image($r('sys.media.ohos_ic_public_arrow_left'))
        .width(20)
        .height(20)
        .fillColor(this.lightMode ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY))
        .objectFit(ImageFit.Contain)
    }
    .width(AppSizes.BACK_BUTTON_SIZE)
    .height(AppSizes.BACK_BUTTON_SIZE)
    .borderRadius(AppSizes.BACK_BUTTON_SIZE / 2)
    .onClick(() => { router.back() })
  }
}

@Component
export struct GlassPanel {
  @BuilderParam content: () => void
  @Prop panelRadius: number = AppSizes.RADIUS_LG
  @Prop panelBgColor: string = AppColors.CARD_BG
  @Prop showBorder: boolean = true
  @Prop showShadow: boolean = true
  @StorageLink('isDarkMode') isDarkMode: boolean = false

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .borderRadius(this.panelRadius)
    .backgroundColor(this.panelBgColor)
    .backgroundBlurStyle(BlurStyle.Thin)
    .border(this.showBorder ? { width: 0.5, color: this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER } : undefined)
    .shadow(this.showShadow ? { radius: 8, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 } : undefined)
  }
}

@Component
export struct GlassSearchBar {
  @Prop placeholder: string = '搜索...'
  @Prop keyword: string = ''
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onSearchClick?: () => void
  onChange?: (value: string) => void

  build() {
    Row() {
      SymbolGlyph($r('sys.symbol.magnifyingglass'))
        .fontSize(16)
        .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
        .margin({ left: AppSizes.SPACING_MD })
      if (this.onSearchClick) {
        Text(this.keyword || this.placeholder)
          .fontSize(AppSizes.FONT_MD)
          .fontColor(this.keyword ? (this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY) : (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT))
          .margin({ left: AppSizes.SPACING_SM })
          .layoutWeight(1)
      } else {
        TextInput({ placeholder: this.placeholder, text: this.keyword })
          .layoutWeight(1)
          .height(AppSizes.SEARCH_HEIGHT)
          .fontSize(AppSizes.FONT_MD)
          .backgroundColor(Color.Transparent)
          .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
          .onChange((value: string) => {
            if (this.onChange) {
              this.onChange(value)
            }
          })
      }
    }
    .width('100%')
    .height(AppSizes.SEARCH_HEIGHT + AppSizes.SPACING_SM)
    .backgroundColor(this.isDarkMode ? DarkColors.SEARCH_BG : AppColors.SEARCH_BG)
    .borderRadius(AppSizes.RADIUS_FULL)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      if (this.onSearchClick) {
        this.onSearchClick()
      }
    })
  }
}
