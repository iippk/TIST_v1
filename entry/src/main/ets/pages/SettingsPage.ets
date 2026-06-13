import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { PreferencesHelper } from '../utils/PreferencesHelper'
import { RdbHelper } from '../utils/RdbHelper'
import { AvatarUtil } from '../utils/AvatarUtil'
import { BackButton } from '../components/GlassPanel'
import { common } from '@kit.AbilityKit'

@Entry
@Component
struct SettingsPage {
  @State nickName: string = ''
  @State userName: string = ''
  @StorageLink('currentUserAvatar') avatarPath: string = ''
  @State showPasswordDialog: boolean = false
  @State showNickNameDialog: boolean = false
  @State oldPassword: string = ''
  @State newPassword: string = ''
  @State confirmPassword: string = ''
  @State newNickName: string = ''
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  private prefHelper: PreferencesHelper = PreferencesHelper.getInstance()
  private rdbHelper: RdbHelper = RdbHelper.getInstance()
  private avatarUtil: AvatarUtil = AvatarUtil.getInstance()

  async aboutToAppear() {
    const userId = await this.prefHelper.getUserId()
    this.nickName = await this.rdbHelper.getUserNickName(userId)
    this.userName = await this.prefHelper.getUserName()
    // 加载头像
    const avatar = await this.rdbHelper.getUserAvatar(userId)
    if (avatar) {
      AppStorage.setOrCreate('currentUserAvatar', avatar)
    }
  }

  async handleChangeAvatar() {
    try {
      // 直接使用页面context，比AppStorage更可靠
      const context = getContext(this) as common.UIAbilityContext
      const path = await this.avatarUtil.pickAvatar(context)
      if (path) {
        const userId = await this.prefHelper.getUserId()
        const success = await this.rdbHelper.updateUserAvatar(userId, path)
        if (success) {
          AppStorage.setOrCreate('currentUserAvatar', path)
          promptAction.showToast({ message: '头像更换成功' })
        } else {
          promptAction.showToast({ message: '头像保存失败' })
        }
      } else {
        promptAction.showToast({ message: '未选择图片或保存失败' })
      }
    } catch (e) {
      console.error('[SettingsPage] 更换头像异常:', JSON.stringify(e))
      promptAction.showToast({ message: '更换头像失败' })
    }
  }

  async handleChangePassword() {
    if (this.oldPassword === '' || this.newPassword === '' || this.confirmPassword === '') {
      promptAction.showToast({ message: '请填写完整信息' })
      return
    }
    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码不一致' })
      return
    }
    if (this.newPassword.length < 6) {
      promptAction.showToast({ message: '新密码至少6位' })
      return
    }
    const userId = await this.prefHelper.getUserId()
    const success = await this.rdbHelper.changePassword(userId, this.oldPassword, this.newPassword)
    if (success) {
      promptAction.showToast({ message: '密码修改成功' })
      this.showPasswordDialog = false
      this.oldPassword = ''
      this.newPassword = ''
      this.confirmPassword = ''
    } else {
      promptAction.showToast({ message: '原密码错误' })
    }
  }

  async handleChangeNickName() {
    if (this.newNickName.trim() === '') {
      promptAction.showToast({ message: '昵称不能为空' })
      return
    }
    const userId = await this.prefHelper.getUserId()
    const success = await this.rdbHelper.changeNickName(userId, this.newNickName.trim())
    if (success) {
      this.nickName = this.newNickName.trim()
      this.userName = this.newNickName.trim()
      // 同步更新到AppStorage，让ProfileTab实时刷新
      AppStorage.setOrCreate('currentUserNickName', this.newNickName.trim())
      promptAction.showToast({ message: '昵称修改成功' })
      this.showNickNameDialog = false
      this.newNickName = ''
    } else {
      promptAction.showToast({ message: '修改失败' })
    }
  }

  async handleDarkModeToggle(value: boolean) {
    this.isDarkMode = value
    await this.prefHelper.setDarkMode(value)
    promptAction.showToast({ message: value ? '深色模式已开启' : '深色模式已关闭' })
  }

  async handleLogout() {
    await this.prefHelper.setLoggedIn(false)
    await this.prefHelper.setUserId('')
    await this.prefHelper.setUserName('')
    promptAction.showToast({ message: '已退出登录' })
    router.back()
  }

  async handleClearHistory() {
    const userId = await this.prefHelper.getUserId()
    await this.rdbHelper.clearHistory(userId)
    promptAction.showToast({ message: '历史记录已清空' })
  }

  async handleClearFavorites() {
    const userId = await this.prefHelper.getUserId()
    const favorites = await this.rdbHelper.getFavorites(userId)
    for (const fav of favorites) {
      await this.rdbHelper.removeFavorite(userId, fav.itemType, fav.itemId)
    }
    promptAction.showToast({ message: '收藏已清空' })
  }

  build() {
    Stack() {
      Column() {
        Text('账号设置')
          .fontSize(AppSizes.FONT_TITLE)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .padding({ left: 60, right: AppSizes.SPACING_LG, top: AppSizes.SAFE_AREA_TOP + AppSizes.SPACING_MD })

        Scroll() {
          Column() {
            // 头像+昵称卡片
            Column() {
              Row() {
                // 头像
                Stack() {
                  if (this.avatarPath) {
                    Image('file://' + this.avatarPath)
                      .width(60).height(60).borderRadius(30)
                      .objectFit(ImageFit.Cover)
                  } else {
                    Column()
                      .width(60).height(60).borderRadius(30)
                      .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    Text(this.nickName ? this.nickName.charAt(0) : '?')
                      .fontSize(24).fontColor(AppColors.PRIMARY).fontWeight(FontWeight.Bold)
                  }
                }
                .width(60).height(60)
                .margin({ right: AppSizes.SPACING_MD })

                Column() {
                  Text(this.nickName)
                    .fontSize(AppSizes.FONT_XL)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Bold)
                  Text('@' + this.userName)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)

                // 更换头像按钮
                Text('更换头像')
                  .fontSize(AppSizes.FONT_SM)
                  .fontColor(AppColors.PRIMARY)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                  .borderRadius(AppSizes.RADIUS_SM)
                  .onClick(() => this.handleChangeAvatar())
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding(AppSizes.SPACING_LG)
            .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
            .borderRadius(AppSizes.RADIUS_LG)

            Text('账号管理')
              .fontSize(AppSizes.FONT_MD)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: AppSizes.SPACING_LG, bottom: AppSizes.SPACING_SM })

            Column() {
              this.SettingItemBuilder('修改昵称', $r('sys.symbol.person'), () => {
                this.showNickNameDialog = true
              })
              Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
              this.SettingItemBuilder('修改密码', $r('sys.symbol.lock'), () => {
                this.showPasswordDialog = true
              })
            }
            .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
            .borderRadius(AppSizes.RADIUS_LG)

            Text('数据管理')
              .fontSize(AppSizes.FONT_MD)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: AppSizes.SPACING_LG, bottom: AppSizes.SPACING_SM })

            Column() {
              this.SettingItemBuilder('清空浏览历史', $r('sys.symbol.clock'), () => {
                this.handleClearHistory()
              })
              Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
              this.SettingItemBuilder('清空收藏', $r('sys.symbol.heart'), () => {
                this.handleClearFavorites()
              })
            }
            .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
            .borderRadius(AppSizes.RADIUS_LG)

            Text('外观设置')
              .fontSize(AppSizes.FONT_MD)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: AppSizes.SPACING_LG, bottom: AppSizes.SPACING_SM })

            Column() {
              Row() {
                SymbolGlyph($r('sys.symbol.moon'))
                  .fontSize(20)
                  .fontColor([AppColors.PRIMARY])
                Text('深色模式')
                  .fontSize(AppSizes.FONT_MD)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                  .margin({ left: AppSizes.SPACING_MD })
                  .layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: this.isDarkMode })
                  .onChange((value: boolean) => {
                    this.handleDarkModeToggle(value)
                  })
              }
              .width('100%')
              .height(52)
              .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
            }
            .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
            .borderRadius(AppSizes.RADIUS_LG)

            Button('退出登录')
              .width('100%')
              .height(AppSizes.BUTTON_HEIGHT_LG)
              .fontSize(AppSizes.FONT_MD)
              .fontColor(AppColors.DANGER)
              .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
              .borderRadius(AppSizes.RADIUS_LG)
              .margin({ top: AppSizes.SPACING_XL })
              .onClick(() => this.handleLogout())
          }
          .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)

      BackButton()
        .position({ x: 16, y: 60 })

      if (this.showPasswordDialog) {
        this.PasswordDialogBuilder()
      }

      if (this.showNickNameDialog) {
        this.NickNameDialogBuilder()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  SettingItemBuilder(title: string, icon: Resource, action: () => void) {
    Row() {
      SymbolGlyph(icon)
        .fontSize(20)
        .fontColor([AppColors.PRIMARY])
      Text(title)
        .fontSize(AppSizes.FONT_MD)
        .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
        .margin({ left: AppSizes.SPACING_MD })
        .layoutWeight(1)
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(16)
        .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
    }
    .width('100%')
    .height(52)
    .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
    .onClick(action)
  }

  @Builder
  PasswordDialogBuilder() {
    Column() {
      Column() {
        Text('修改密码')
          .fontSize(AppSizes.FONT_LG)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .margin({ bottom: AppSizes.SPACING_LG })

        TextInput({ placeholder: '请输入原密码' })
          .type(InputType.Password)
          .height(AppSizes.BUTTON_HEIGHT)
          .width('100%')
          .borderRadius(AppSizes.RADIUS_SM)
          .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
          .onChange((value: string) => { this.oldPassword = value })

        TextInput({ placeholder: '请输入新密码（至少6位）' })
          .type(InputType.Password)
          .height(AppSizes.BUTTON_HEIGHT)
          .width('100%')
          .borderRadius(AppSizes.RADIUS_SM)
          .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
          .margin({ top: AppSizes.SPACING_MD })
          .onChange((value: string) => { this.newPassword = value })

        TextInput({ placeholder: '请确认新密码' })
          .type(InputType.Password)
          .height(AppSizes.BUTTON_HEIGHT)
          .width('100%')
          .borderRadius(AppSizes.RADIUS_SM)
          .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
          .margin({ top: AppSizes.SPACING_MD })
          .onChange((value: string) => { this.confirmPassword = value })

        Row({ space: AppSizes.SPACING_MD }) {
          Button('取消')
            .layoutWeight(1)
            .height(AppSizes.BUTTON_HEIGHT)
            .fontSize(AppSizes.FONT_MD)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
            .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
            .borderRadius(AppSizes.RADIUS_SM)
            .onClick(() => {
              this.showPasswordDialog = false
              this.oldPassword = ''
              this.newPassword = ''
              this.confirmPassword = ''
            })
          Button('确认修改')
            .layoutWeight(1)
            .height(AppSizes.BUTTON_HEIGHT)
            .fontSize(AppSizes.FONT_MD)
            .fontColor(AppColors.TEXT_WHITE)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppSizes.RADIUS_SM)
            .onClick(() => this.handleChangePassword())
        }
        .width('100%')
        .margin({ top: AppSizes.SPACING_LG })
      }
      .padding(AppSizes.SPACING_LG)
      .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
      .borderRadius(AppSizes.RADIUS_LG)
      .width('85%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.4)')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  NickNameDialogBuilder() {
    Column() {
      Column() {
        Text('修改昵称')
          .fontSize(AppSizes.FONT_LG)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .margin({ bottom: AppSizes.SPACING_LG })

        TextInput({ placeholder: '请输入新昵称', text: this.nickName })
          .height(AppSizes.BUTTON_HEIGHT)
          .width('100%')
          .borderRadius(AppSizes.RADIUS_SM)
          .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
          .onChange((value: string) => { this.newNickName = value })

        Row({ space: AppSizes.SPACING_MD }) {
          Button('取消')
            .layoutWeight(1)
            .height(AppSizes.BUTTON_HEIGHT)
            .fontSize(AppSizes.FONT_MD)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
            .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
            .borderRadius(AppSizes.RADIUS_SM)
            .onClick(() => {
              this.showNickNameDialog = false
              this.newNickName = ''
            })
          Button('确认修改')
            .layoutWeight(1)
            .height(AppSizes.BUTTON_HEIGHT)
            .fontSize(AppSizes.FONT_MD)
            .fontColor(AppColors.TEXT_WHITE)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppSizes.RADIUS_SM)
            .onClick(() => this.handleChangeNickName())
        }
        .width('100%')
        .margin({ top: AppSizes.SPACING_LG })
      }
      .padding(AppSizes.SPACING_LG)
      .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
      .borderRadius(AppSizes.RADIUS_LG)
      .width('85%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.4)')
    .justifyContent(FlexAlign.Center)
  }
}
