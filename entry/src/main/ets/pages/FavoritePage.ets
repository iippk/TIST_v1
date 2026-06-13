import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { Constants } from '../common/Constants'
import { FavoriteItem } from '../model/Common'
import { PreferencesHelper } from '../utils/PreferencesHelper'
import { RdbHelper } from '../utils/RdbHelper'
import { BackButton } from '../components/GlassPanel'
import { ImageUtil } from '../utils/ImageUtil'

@Entry
@Component
struct FavoritePage {
  @State favoriteList: FavoriteItem[] = []
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State historyList: FavoriteItem[] = []
  @State isLoggedIn: boolean = false
  @State selectedType: string = '全部'
  @State currentTab: string = 'favorite'
  @State favoriteCount: number = 0
  @State historyCount: number = 0
  @State nickName: string = '游客'
  private prefHelper: PreferencesHelper = PreferencesHelper.getInstance()
  private rdbHelper: RdbHelper = RdbHelper.getInstance()

  async aboutToAppear() {
    this.isLoggedIn = await this.prefHelper.isLoggedIn()
    const params = router.getParams() as Record<string, Object>
    if (params && params['tab']) {
      this.currentTab = params['tab'] as string
    }
    if (this.isLoggedIn) {
      const userId = await this.prefHelper.getUserId()
      this.nickName = await this.rdbHelper.getUserNickName(userId)
      await this.loadData()
    }
  }

  async loadData() {
    if (!this.isLoggedIn) return
    const userId = await this.prefHelper.getUserId()
    this.favoriteCount = await this.rdbHelper.getFavoriteCount(userId)
    this.historyCount = await this.rdbHelper.getHistoryCount(userId)
    if (this.currentTab === 'favorite') {
      await this.loadFavorites()
    } else {
      await this.loadHistory()
    }
  }

  async loadFavorites() {
    const userId = await this.prefHelper.getUserId()
    const type = this.selectedType === '全部' ? undefined : this.selectedType
    this.favoriteList = await this.rdbHelper.getFavorites(userId, type)
  }

  async loadHistory() {
    const userId = await this.prefHelper.getUserId()
    this.historyList = await this.rdbHelper.getHistoryList(userId)
  }

  async removeFavorite(item: FavoriteItem) {
    const userId = await this.prefHelper.getUserId()
    await this.rdbHelper.removeFavorite(userId, item.itemType, item.itemId)
    promptAction.showToast({ message: '已取消收藏' })
    await this.loadData()
  }

  async clearAllHistory() {
    const userId = await this.prefHelper.getUserId()
    await this.rdbHelper.clearHistory(userId)
    promptAction.showToast({ message: '历史记录已清空' })
    await this.loadData()
  }

  build() {
    Stack() {
      Column() {
        Row() {
          BackButton()
            .width(AppSizes.BACK_BUTTON_SIZE)
            .height(AppSizes.BACK_BUTTON_SIZE)
          Text(this.currentTab === 'favorite' ? '我的收藏' : '浏览历史')
            .fontSize(AppSizes.FONT_TITLE)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ left: AppSizes.SPACING_SM })
            .layoutWeight(1)
          if (this.currentTab === 'history' && this.historyList.length > 0) {
          Text('清空')
            .fontSize(AppSizes.FONT_SM)
            .fontColor(AppColors.DANGER)
            .onClick(() => this.clearAllHistory())
          }
        }
        .width('100%')
        .height(AppSizes.BACK_BUTTON_SIZE)
        .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_LG })
        .alignItems(VerticalAlign.Center)

        Row({ space: AppSizes.SPACING_SM }) {
          Text('收藏')
            .fontSize(AppSizes.FONT_SM)
            .fontColor(this.currentTab === 'favorite' ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
            .backgroundColor(this.currentTab === 'favorite' ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
            .borderRadius(AppSizes.RADIUS_FULL)
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .onClick(() => { this.currentTab = 'favorite'; this.loadData() })
          Text('历史')
            .fontSize(AppSizes.FONT_SM)
            .fontColor(this.currentTab === 'history' ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
            .backgroundColor(this.currentTab === 'history' ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
            .borderRadius(AppSizes.RADIUS_FULL)
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .onClick(() => { this.currentTab = 'history'; this.loadData() })
        }
        .padding({ left: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })

        if (this.currentTab === 'favorite') {
          Row({ space: AppSizes.SPACING_SM }) {
            Text('全部')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.selectedType === '全部' ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
              .backgroundColor(this.selectedType === '全部' ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
              .borderRadius(AppSizes.RADIUS_FULL)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => { this.selectedType = '全部'; this.loadFavorites() })
            Text('景点')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.selectedType === Constants.FAVORITE_TYPE_SCENIC ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
              .backgroundColor(this.selectedType === Constants.FAVORITE_TYPE_SCENIC ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
              .borderRadius(AppSizes.RADIUS_FULL)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => { this.selectedType = Constants.FAVORITE_TYPE_SCENIC; this.loadFavorites() })
            Text('美食')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.selectedType === Constants.FAVORITE_TYPE_FOOD ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
              .backgroundColor(this.selectedType === Constants.FAVORITE_TYPE_FOOD ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
              .borderRadius(AppSizes.RADIUS_FULL)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => { this.selectedType = Constants.FAVORITE_TYPE_FOOD; this.loadFavorites() })
          }
          .padding({ left: AppSizes.SPACING_LG, top: AppSizes.SPACING_XS })
        }

        if (!this.isLoggedIn) {
          Column() {
            SymbolGlyph($r('sys.symbol.lock'))
              .fontSize(40)
              .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
            Text('请先登录')
              .fontSize(AppSizes.FONT_LG)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
              .margin({ top: AppSizes.SPACING_MD })
            Button('去登录')
              .width(120).height(AppSizes.BUTTON_HEIGHT).fontSize(AppSizes.FONT_MD).fontColor(AppColors.TEXT_WHITE)
              .backgroundColor(AppColors.PRIMARY).borderRadius(AppSizes.RADIUS_SM)
              .margin({ top: AppSizes.SPACING_LG })
              .onClick(() => { router.pushUrl({ url: 'pages/LoginPage' }) })
          }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else if (this.currentTab === 'favorite' && this.favoriteList.length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.archivebox'))
              .fontSize(40)
              .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
            Text('暂无收藏')
              .fontSize(AppSizes.FONT_LG)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
              .margin({ top: AppSizes.SPACING_MD })
          }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else if (this.currentTab === 'history' && this.historyList.length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.clock'))
              .fontSize(40)
              .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
            Text('暂无浏览记录')
              .fontSize(AppSizes.FONT_LG)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
              .margin({ top: AppSizes.SPACING_MD })
          }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else {
          List({ space: AppSizes.SPACING_MD }) {
            ForEach(this.currentTab === 'favorite' ? this.favoriteList : this.historyList, (item: FavoriteItem) => {
              ListItem() {
                Row() {
                  Image(ImageUtil.resolve(item.itemImage)).width(80).height(80).objectFit(ImageFit.Cover)
                    .borderRadius(AppSizes.RADIUS_MD).alt($r('app.media.foreground'))
                  Column() {
                    Text(item.itemName).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                      .fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.itemType === Constants.FAVORITE_TYPE_SCENIC ? '景点' : '美食')
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(AppColors.TAG_TEXT)
                      .backgroundColor(AppColors.TAG_BG)
                      .borderRadius(AppSizes.RADIUS_XS)
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                      .margin({ top: AppSizes.SPACING_XXS })
                    Text(item.createTime).fontSize(AppSizes.FONT_XS).fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .margin({ top: AppSizes.SPACING_XXS })
                  }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
                  if (this.currentTab === 'favorite') {
                    SymbolGlyph($r('sys.symbol.heart_fill'))
                      .fontSize(20)
                      .fontColor([AppColors.PRIMARY])
                      .onClick(() => this.removeFavorite(item))
                  }
                }
                .width('100%').padding(AppSizes.SPACING_MD)
                .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
                .borderRadius(AppSizes.RADIUS_MD)
                .shadow({ radius: 4, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
                .onClick(() => {
                  if (item.itemType === Constants.FAVORITE_TYPE_SCENIC) {
                    router.pushUrl({ url: 'pages/ScenicDetailPage', params: { scenicId: item.itemId } })
                  } else {
                    router.pushUrl({ url: 'pages/FoodDetailPage', params: { foodId: item.itemId } })
                  }
                })
              }
            })
          }.layoutWeight(1).padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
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
