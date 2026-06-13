import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { RdbHelper } from '../utils/RdbHelper'
import { BackButton } from '../components/GlassPanel'
import { NotificationItem } from '../model/Common'

@Entry
@Component
struct NotificationPage {
  @State notifications: NotificationItem[] = []
  @State unreadCount: number = 0
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  private rdbHelper: RdbHelper = RdbHelper.getInstance()

  async aboutToAppear() {
    await this.loadNotifications()
  }

  async loadNotifications() {
    this.notifications = await this.rdbHelper.getNotifications()
    this.unreadCount = await this.rdbHelper.getUnreadNotificationCount()
  }

  async handleMarkAllRead() {
    await this.rdbHelper.markAllNotificationsRead()
    promptAction.showToast({ message: '已全部标为已读' })
    await this.loadNotifications()
  }

  async handleItemClick(item: NotificationItem) {
    if (!item.isRead && item.id) {
      await this.rdbHelper.markNotificationRead(item.id)
      await this.loadNotifications()
    }
  }

  private formatTime(timeStr: string): string {
    const time = parseInt(timeStr)
    if (isNaN(time)) return ''
    const now = Date.now()
    const diff = now - time
    if (diff < 60000) return '刚刚'
    if (diff < 3600000) return `${Math.floor(diff / 60000)}分钟前`
    if (diff < 86400000) return `${Math.floor(diff / 3600000)}小时前`
    if (diff < 604800000) return `${Math.floor(diff / 86400000)}天前`
    const date = new Date(time)
    return `${date.getMonth() + 1}月${date.getDate()}日`
  }

  private getTypeIcon(type: string): Resource {
    if (type === 'tips') return $r('sys.symbol.lightbulb')
    if (type === 'update') return $r('sys.symbol.arrow_clockwise')
    return $r('sys.symbol.bell')
  }

  build() {
    Stack() {
      Column() {
        Row() {
          BackButton()
            .width(AppSizes.BACK_BUTTON_SIZE)
            .height(AppSizes.BACK_BUTTON_SIZE)
          Text('消息通知')
            .fontSize(AppSizes.FONT_TITLE)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ left: AppSizes.SPACING_SM })
            .layoutWeight(1)
        }
        .width('100%')
        .height(AppSizes.BACK_BUTTON_SIZE)
        .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_LG })
        .alignItems(VerticalAlign.Center)

        if (this.unreadCount > 0) {
          Row() {
            Text(`${this.unreadCount}条未读`)
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
            Blank()
            Text('全部已读')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(AppColors.PRIMARY)
              .onClick(() => this.handleMarkAllRead())
          }
          .width('100%')
          .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_SM, bottom: AppSizes.SPACING_SM })
        }

        if (this.notifications.length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.bell'))
              .fontSize(48)
              .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
            Text('暂无消息')
              .fontSize(AppSizes.FONT_LG)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
              .margin({ top: AppSizes.SPACING_MD })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: AppSizes.SPACING_SM }) {
            ForEach(this.notifications, (item: NotificationItem) => {
              ListItem() {
                Row() {
                  Stack() {
                    Column()
                      .width(40)
                      .height(40)
                      .borderRadius(AppSizes.RADIUS_FULL)
                      .backgroundColor(item.isRead ? (this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND) : (this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT))
                    SymbolGlyph(this.getTypeIcon(item.type))
                      .fontSize(20)
                      .fontColor([item.isRead ? (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT) : AppColors.PRIMARY])
                  }
                  Column() {
                    Row() {
                      Text(item.title)
                        .fontSize(AppSizes.FONT_MD)
                        .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                        .fontWeight(FontWeight.Medium)
                        .layoutWeight(1)
                      if (!item.isRead) {
                        Column()
                          .width(8)
                          .height(8)
                          .borderRadius(4)
                          .backgroundColor(AppColors.DANGER)
                      }
                    }
                    .width('100%')
                    Text(item.content)
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: AppSizes.SPACING_XXS })
                    Text(this.formatTime(item.createTime))
                      .fontSize(AppSizes.FONT_XS)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .margin({ top: AppSizes.SPACING_XXS })
                  }
                  .layoutWeight(1)
                  .margin({ left: AppSizes.SPACING_MD })
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding(AppSizes.SPACING_MD)
                .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
                .borderRadius(AppSizes.RADIUS_MD)
                .opacity(item.isRead ? 0.7 : 1.0)
                .onClick(() => this.handleItemClick(item))
              }
            })
          }
          .layoutWeight(1)
          .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_SM })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: AppSizes.SAFE_AREA_TOP + AppSizes.SPACING_SM })
      .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
    }
    .width('100%')
    .height('100%')
  }
}
