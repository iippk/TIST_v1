import { router } from '@kit.ArkUI'
import { Constants } from '../common/Constants'
import { AppColors, AppSizes } from '../common/Theme'
import { PreferencesHelper } from '../utils/PreferencesHelper'

@Entry
@Component
struct SplashPage {
  @State logoScale: number = 0.3
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State logoOpacity: number = 0
  @State textOpacity: number = 0
  @State textTranslateY: number = 30
  @State bgOpacity: number = 0

  async aboutToAppear() {
    setTimeout(() => {
      animateTo({ duration: 800, curve: Curve.EaseOut }, () => { this.bgOpacity = 1 })
    }, 100)
    setTimeout(() => {
      animateTo({ duration: 600, curve: Curve.EaseOut }, () => { this.logoScale = 1; this.logoOpacity = 1 })
    }, 300)
    setTimeout(() => {
      animateTo({ duration: 500, curve: Curve.EaseOut }, () => { this.textOpacity = 1; this.textTranslateY = 0 })
    }, 800)
    setTimeout(async () => {
      const prefHelper = PreferencesHelper.getInstance()
      const isLoggedIn = await prefHelper.isLoggedIn()
      if (isLoggedIn) {
        router.replaceUrl({ url: 'pages/HomePage' })
      } else {
        router.replaceUrl({ url: 'pages/LoginPage' })
      }
    }, Constants.SPLASH_DURATION)
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[AppColors.GRADIENT_START, 0], [AppColors.GRADIENT_END, 0.6], ['#B8D4FF', 1]]
        })
        .opacity(this.bgOpacity)

      Column() {
        Stack() {
          Column()
            .width(100)
            .height(100)
            .borderRadius(AppSizes.RADIUS_XL)
            .backgroundColor('#33FFFFFF')
            .backgroundBlurStyle(BlurStyle.Thin)
          Column()
            .width(80)
            .height(80)
            .borderRadius(AppSizes.RADIUS_LG)
            .backgroundColor('#55FFFFFF')
            .backgroundBlurStyle(BlurStyle.Thin)
          Text('ST')
            .fontSize(36)
            .fontColor(AppColors.TEXT_WHITE)
            .fontWeight(FontWeight.Bold)
        }
        .scale({ x: this.logoScale, y: this.logoScale })
        .opacity(this.logoOpacity)

        Text('汕头旅游')
          .fontSize(AppSizes.FONT_HERO)
          .fontColor(AppColors.TEXT_WHITE)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(6)
          .margin({ top: AppSizes.SPACING_XL })
          .opacity(this.textOpacity)
          .translate({ y: this.textTranslateY })

        Text('SHANTOU TRAVEL')
          .fontSize(AppSizes.FONT_SM)
          .fontColor('#CCFFFFFF')
          .letterSpacing(8)
          .margin({ top: AppSizes.SPACING_SM })
          .opacity(this.textOpacity)
          .translate({ y: this.textTranslateY })

        Row().width(40).height(2).backgroundColor('#66FFFFFF').borderRadius(1)
          .margin({ top: AppSizes.SPACING_LG })
          .opacity(this.textOpacity)
          .translate({ y: this.textTranslateY })

        Text('探索潮汕 · 品味美食 · 发现美好')
          .fontSize(AppSizes.FONT_SM)
          .fontColor('#AAFFFFFF')
          .margin({ top: AppSizes.SPACING_MD })
          .opacity(this.textOpacity)
          .translate({ y: this.textTranslateY })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      Column() {
        Text('v1.0.0')
          .fontSize(AppSizes.FONT_XS)
          .fontColor('#66FFFFFF')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ bottom: 60 })
    }
    .width('100%')
    .height('100%')
  }
}
