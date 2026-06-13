import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { PreferencesHelper } from '../utils/PreferencesHelper'
import { RdbHelper } from '../utils/RdbHelper'
import { BackButton } from '../components/GlassPanel'

@Entry
@Component
struct LoginPage {
  @State account: string = ''
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State password: string = ''
  @State rememberPassword: boolean = false
  @State isRegister: boolean = false
  @State nickName: string = ''
  @State isLoading: boolean = false
  @State headerOpacity: number = 0
  @State cardTranslateY: number = 40
  @State cardOpacity: number = 0

  async aboutToAppear() {
    const prefHelper = PreferencesHelper.getInstance()
    const remember = await prefHelper.isRememberPassword()
    if (remember) {
      this.rememberPassword = true
      this.account = await prefHelper.getSavedAccount()
      this.password = await prefHelper.getSavedPassword()
    }
    setTimeout(() => {
      animateTo({ duration: 600, curve: Curve.EaseOut }, () => { this.headerOpacity = 1 })
    }, 100)
    setTimeout(() => {
      animateTo({ duration: 600, curve: Curve.EaseOut }, () => { this.cardTranslateY = 0; this.cardOpacity = 1 })
    }, 300)
  }

  async handleLogin() {
    if (!this.account) { promptAction.showToast({ message: '请输入账号' }); return }
    if (!this.password) { promptAction.showToast({ message: '请输入密码' }); return }
    this.isLoading = true
    const rdbHelper = RdbHelper.getInstance()
    const userId = await rdbHelper.loginUser(this.account, this.password)
    this.isLoading = false
    if (userId) {
      const prefHelper = PreferencesHelper.getInstance()
      await prefHelper.saveLoginInfo(userId, this.account)
      if (this.rememberPassword) {
        await prefHelper.setRememberPassword(true)
        await prefHelper.setSavedAccount(this.account)
        await prefHelper.setSavedPassword(this.password)
      } else {
        await prefHelper.setRememberPassword(false)
        await prefHelper.setSavedAccount('')
        await prefHelper.setSavedPassword('')
      }
      promptAction.showToast({ message: '登录成功' })
      router.replaceUrl({ url: 'pages/HomePage' })
    } else {
      promptAction.showToast({ message: '账号或密码错误' })
    }
  }

  async handleRegister() {
    if (!this.account) { promptAction.showToast({ message: '请输入账号' }); return }
    if (!this.password) { promptAction.showToast({ message: '请输入密码' }); return }
    if (!this.nickName) { promptAction.showToast({ message: '请输入昵称' }); return }
    this.isLoading = true
    const rdbHelper = RdbHelper.getInstance()
    const userId = Date.now().toString()
    const success = await rdbHelper.registerUser(userId, this.account, this.password, this.nickName)
    this.isLoading = false
    if (success) {
      promptAction.showToast({ message: '注册成功，请登录' })
      this.isRegister = false
      this.nickName = ''
    } else {
      promptAction.showToast({ message: '注册失败，账号可能已存在' })
    }
  }

  build() {
    Stack() {
      Column() {
        Column() {
          Stack() {
            Column()
              .width(64)
              .height(64)
              .borderRadius(AppSizes.RADIUS_LG)
              .backgroundColor(AppColors.PRIMARY)
            Text('ST')
              .fontSize(28)
              .fontColor(AppColors.TEXT_WHITE)
              .fontWeight(FontWeight.Bold)
          }
          .margin({ top: 80 })

          Text(this.isRegister ? '创建新账号' : '欢迎回来')
            .fontSize(AppSizes.FONT_TITLE)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ top: AppSizes.SPACING_XL })

          Text(this.isRegister ? '注册后即可收藏景点和美食' : '登录以获取完整的旅游体验')
            .fontSize(AppSizes.FONT_MD)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
            .margin({ top: AppSizes.SPACING_XS })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .opacity(this.headerOpacity)

        Column() {
          Column() {
            Row() {
              SymbolGlyph($r('sys.symbol.person'))
                .fontSize(18)
                .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                .margin({ right: AppSizes.SPACING_SM })
              TextInput({ placeholder: '请输入账号', text: this.account })
                .layoutWeight(1)
                .height(48)
                .fontSize(AppSizes.FONT_MD)
                .backgroundColor(Color.Transparent)
                .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                .onChange((value: string) => { this.account = value })
            }
            .width('100%')
            .height(48)
            .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
            .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
            .borderRadius(AppSizes.RADIUS_MD)

            Row() {
              SymbolGlyph($r('sys.symbol.lock'))
                .fontSize(18)
                .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                .margin({ right: AppSizes.SPACING_SM })
              TextInput({ placeholder: '请输入密码', text: this.password })
                .layoutWeight(1)
                .height(48)
                .fontSize(AppSizes.FONT_MD)
                .backgroundColor(Color.Transparent)
                .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                .type(InputType.Password)
                .onChange((value: string) => { this.password = value })
            }
            .width('100%')
            .height(48)
            .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
            .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
            .borderRadius(AppSizes.RADIUS_MD)
            .margin({ top: AppSizes.SPACING_MD })

            if (this.isRegister) {
              Row() {
                SymbolGlyph($r('sys.symbol.square_and_pencil'))
                  .fontSize(18)
                  .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                  .margin({ right: AppSizes.SPACING_SM })
                TextInput({ placeholder: '请输入昵称', text: this.nickName })
                  .layoutWeight(1)
                  .height(48)
                  .fontSize(AppSizes.FONT_MD)
                  .backgroundColor(Color.Transparent)
                  .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                  .onChange((value: string) => { this.nickName = value })
              }
              .width('100%')
              .height(48)
              .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
              .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
              .borderRadius(AppSizes.RADIUS_MD)
              .margin({ top: AppSizes.SPACING_MD })
            }

            if (!this.isRegister) {
              Row() {
                Row() {
                  Checkbox()
                    .select(this.rememberPassword)
                    .onChange((checked: boolean) => { this.rememberPassword = checked })
                    .width(18)
                    .height(18)
                  Text('记住密码')
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                    .margin({ left: AppSizes.SPACING_XS })
                }
                Text('忘记密码?')
                  .fontSize(AppSizes.FONT_SM)
                  .fontColor(AppColors.PRIMARY)
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ top: AppSizes.SPACING_MD })
            }

            Button(this.isRegister ? '注 册' : '登 录')
              .width('100%')
              .height(AppSizes.BUTTON_HEIGHT_LG)
              .fontSize(AppSizes.FONT_LG)
              .fontColor(AppColors.TEXT_WHITE)
              .fontWeight(FontWeight.Bold)
              .backgroundColor(this.isLoading ? AppColors.PRIMARY_DISABLED : AppColors.PRIMARY)
              .borderRadius(AppSizes.RADIUS_MD)
              .margin({ top: AppSizes.SPACING_XXL })
              .enabled(!this.isLoading)
              .shadow({ radius: 12, color: '#1A007DFF', offsetX: 0, offsetY: 4 })
              .onClick(() => {
                if (this.isRegister) { this.handleRegister() } else { this.handleLogin() }
              })

            Row() {
              Column().width(40).height(0.5).backgroundColor(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
              Text(this.isRegister ? '已有账号' : '其他方式')
                .fontSize(AppSizes.FONT_SM)
                .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                .margin({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
              Column().width(40).height(0.5).backgroundColor(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
            }
            .margin({ top: AppSizes.SPACING_XXL })
            .justifyContent(FlexAlign.Center)

            Row() {
              Text(this.isRegister ? '已有账号？' : '还没有账号？')
                .fontSize(AppSizes.FONT_MD)
                .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
              Text(this.isRegister ? '去登录' : '立即注册')
                .fontSize(AppSizes.FONT_MD)
                .fontColor(AppColors.PRIMARY)
                .fontWeight(FontWeight.Bold)
                .margin({ left: AppSizes.SPACING_XS })
                .onClick(() => { this.isRegister = !this.isRegister })
            }
            .margin({ top: AppSizes.SPACING_XL })
            .justifyContent(FlexAlign.Center)
          }
          .width('100%')
          .padding(AppSizes.SPACING_XL)
          .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
          .borderRadius(AppSizes.RADIUS_XL)
          .shadow({ radius: 12, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 4 })
          .margin({ top: AppSizes.SPACING_XL })
        }
        .width('100%')
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG })
        .opacity(this.cardOpacity)
        .translate({ y: this.cardTranslateY })

        Blank()

        Text('测试账号: admin / 123456')
          .fontSize(AppSizes.FONT_XS)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
          .margin({ bottom: 40 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)

      BackButton()
        .position({ x: 16, y: 60 })
    }
    .width('100%')
    .height('100%')
  }
}
