import { router } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { ScenicSpot } from '../model/ScenicSpot'
import { Food } from '../model/Food'
import { Article } from '../model/Article'
import { RdbHelper } from '../utils/RdbHelper'
import { BackButton } from '../components/GlassPanel'
import { ImageUtil } from '../utils/ImageUtil'

@Entry
@Component
struct SearchPage {
  @State searchKeyword: string = ''
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State currentTab: string = 'scenic'
  @State searchResults: ScenicSpot[] | Food[] | Article[] = []
  @State hasSearched: boolean = false
  private rdbHelper: RdbHelper = RdbHelper.getInstance()

  async aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params.tab) {
      this.currentTab = params.tab
    }
  }

  async doSearch() {
    if (!this.searchKeyword.trim()) {
      return
    }
    this.hasSearched = true
    const keyword = this.searchKeyword.trim()
    if (this.currentTab === 'scenic') {
      this.searchResults = await this.rdbHelper.searchScenic(keyword)
    } else if (this.currentTab === 'food') {
      this.searchResults = await this.rdbHelper.searchFood(keyword)
    } else {
      this.searchResults = await this.rdbHelper.searchArticle(keyword)
    }
  }

  build() {
    Stack() {
      Column() {
        Column() {
          Row() {
            BackButton()
              .width(AppSizes.BACK_BUTTON_SIZE)
              .height(AppSizes.BACK_BUTTON_SIZE)
              .margin({ right: AppSizes.SPACING_SM })
            Row() {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(16)
                .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                .margin({ left: AppSizes.SPACING_MD })
              TextInput({ placeholder: '搜索关键词...', text: this.searchKeyword })
                .layoutWeight(1)
                .height(AppSizes.SEARCH_HEIGHT)
                .fontSize(AppSizes.FONT_MD)
                .backgroundColor(Color.Transparent)
                .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                .onChange((value: string) => { this.searchKeyword = value })
            }
            .layoutWeight(1)
            .height(AppSizes.BACK_BUTTON_SIZE)
            .backgroundColor(this.isDarkMode ? DarkColors.SEARCH_BG : AppColors.SEARCH_BG)
            .borderRadius(AppSizes.RADIUS_FULL)
            .alignItems(VerticalAlign.Center)

            Text('搜索')
              .fontSize(AppSizes.FONT_MD)
              .fontColor(AppColors.PRIMARY)
              .fontWeight(FontWeight.Medium)
              .margin({ left: AppSizes.SPACING_SM })
              .onClick(() => this.doSearch())
          }
          .width('100%')
          .height(AppSizes.BACK_BUTTON_SIZE)
          .padding({ left: AppSizes.SPACING_SM, right: AppSizes.SPACING_SM })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SAFE_AREA_TOP + AppSizes.SPACING_SM })
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)

        Row({ space: AppSizes.SPACING_XL }) {
          Text('景点')
            .fontSize(AppSizes.FONT_MD)
            .fontColor(this.currentTab === 'scenic' ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
            .fontWeight(this.currentTab === 'scenic' ? FontWeight.Medium : FontWeight.Normal)
            .padding({ top: AppSizes.SPACING_MD, bottom: AppSizes.SPACING_SM })
            .borderWidth({ bottom: this.currentTab === 'scenic' ? 2 : 0 })
            .borderColor(AppColors.PRIMARY)
            .onClick(() => { this.currentTab = 'scenic'; this.hasSearched = false })
          Text('美食')
            .fontSize(AppSizes.FONT_MD)
            .fontColor(this.currentTab === 'food' ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
            .fontWeight(this.currentTab === 'food' ? FontWeight.Medium : FontWeight.Normal)
            .padding({ top: AppSizes.SPACING_MD, bottom: AppSizes.SPACING_SM })
            .borderWidth({ bottom: this.currentTab === 'food' ? 2 : 0 })
            .borderColor(AppColors.PRIMARY)
            .onClick(() => { this.currentTab = 'food'; this.hasSearched = false })
          Text('攻略')
            .fontSize(AppSizes.FONT_MD)
            .fontColor(this.currentTab === 'article' ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
            .fontWeight(this.currentTab === 'article' ? FontWeight.Medium : FontWeight.Normal)
            .padding({ top: AppSizes.SPACING_MD, bottom: AppSizes.SPACING_SM })
            .borderWidth({ bottom: this.currentTab === 'article' ? 2 : 0 })
            .borderColor(AppColors.PRIMARY)
            .onClick(() => { this.currentTab = 'article'; this.hasSearched = false })
        }
        .width('100%')
        .padding({ left: AppSizes.SPACING_XL })
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)

        if (!this.hasSearched) {
          Column() {
            Text('热门搜索')
              .fontSize(AppSizes.FONT_MD)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
              .margin({ top: AppSizes.SPACING_XL, left: AppSizes.SPACING_LG })
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(['汕头', '牛肉丸', '南澳岛', '小公园', '卤鹅', '礐石'], (tag: string) => {
                Text(tag)
                  .fontSize(AppSizes.FONT_MD)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                  .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
                  .borderRadius(AppSizes.RADIUS_SM)
                  .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD, top: AppSizes.SPACING_XS, bottom: AppSizes.SPACING_XS })
                  .margin({ right: AppSizes.SPACING_SM, bottom: AppSizes.SPACING_SM })
                  .onClick(() => { this.searchKeyword = tag; this.doSearch() })
              })
            }
            .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
          }.width('100%').layoutWeight(1)
        } else if (this.searchResults.length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.magnifyingglass'))
              .fontSize(40)
              .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
            Text('未找到相关结果')
              .fontSize(AppSizes.FONT_LG)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
              .margin({ top: AppSizes.SPACING_MD })
          }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else {
          List({ space: AppSizes.SPACING_MD }) {
            if (this.currentTab === 'scenic') {
              ForEach(this.searchResults as ScenicSpot[], (spot: ScenicSpot) => {
                ListItem() {
                  Row() {
                    Image(ImageUtil.resolve(spot.images[0])).width(80).height(80).objectFit(ImageFit.Cover)
                      .borderRadius(AppSizes.RADIUS_MD).alt($r('app.media.foreground'))
                    Column() {
                      Text(spot.name).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                        .fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(spot.category + ' · ' + spot.area).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY)
                        .margin({ top: AppSizes.SPACING_XXS })
                      Row() {
                        SymbolGlyph($r('sys.symbol.star_fill')).fontSize(12).fontColor([AppColors.PRIMARY])
                        Text(spot.rating.toFixed(1)).fontSize(AppSizes.FONT_XS).fontColor(AppColors.PRIMARY).margin({ left: 2 })
                      }.margin({ top: AppSizes.SPACING_XXS })
                    }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
                  }
                  .width('100%').padding(AppSizes.SPACING_MD)
                  .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
                  .borderRadius(AppSizes.RADIUS_MD)
                  .onClick(() => { router.pushUrl({ url: 'pages/ScenicDetailPage', params: { scenicId: spot.id } }) })
                }
              })
            } else if (this.currentTab === 'food') {
              ForEach(this.searchResults as Food[], (food: Food) => {
                ListItem() {
                  Row() {
                    Image(ImageUtil.resolve(food.images[0])).width(80).height(80).objectFit(ImageFit.Cover)
                      .borderRadius(AppSizes.RADIUS_MD).alt($r('app.media.foreground'))
                    Column() {
                      Text(food.name).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                        .fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(food.category).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY).margin({ top: AppSizes.SPACING_XXS })
                      Text(food.avgPrice).fontSize(AppSizes.FONT_SM).fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                        .margin({ top: AppSizes.SPACING_XXS })
                    }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
                  }
                  .width('100%').padding(AppSizes.SPACING_MD)
                  .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
                  .borderRadius(AppSizes.RADIUS_MD)
                  .onClick(() => { router.pushUrl({ url: 'pages/FoodDetailPage', params: { foodId: food.id } }) })
                }
              })
            } else {
              ForEach(this.searchResults as Article[], (article: Article) => {
                ListItem() {
                  Row() {
                    Image(ImageUtil.resolve(article.coverImage)).width(80).height(80).objectFit(ImageFit.Cover)
                      .borderRadius(AppSizes.RADIUS_MD).alt($r('app.media.foreground'))
                    Column() {
                      Text(article.title).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                        .fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(article.category).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY).margin({ top: AppSizes.SPACING_XXS })
                      Text(`${article.readCount}阅读`).fontSize(AppSizes.FONT_XS).fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                        .margin({ top: AppSizes.SPACING_XXS })
                    }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
                  }
                  .width('100%').padding(AppSizes.SPACING_MD)
                  .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
                  .borderRadius(AppSizes.RADIUS_MD)
                  .onClick(() => { router.pushUrl({ url: 'pages/ArticleDetailPage', params: { articleId: article.id } }) })
                }
              })
            }
          }.layoutWeight(1).padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
    }
    .width('100%')
    .height('100%')
  }
}
