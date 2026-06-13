import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors, GlassColors, GlassColorsDark } from '../common/Theme'
import { Constants } from '../common/Constants'
import { ScenicSpot, scenicCategories, scenicAreas } from '../model/ScenicSpot'
import { Food, foodCategories } from '../model/Food'
import { Article } from '../model/Article'
import { BannerItem, WeatherInfo } from '../model/Common'
import { HttpHelper } from '../utils/HttpHelper'
import { PreferencesHelper } from '../utils/PreferencesHelper'
import { RdbHelper } from '../utils/RdbHelper'
import { FloatingDock, DockItemData } from '../components/FloatingDock'
import { ImageUtil } from '../utils/ImageUtil'
import { LocationUtil } from '../utils/LocationUtil'

const dockItems: DockItemData[] = [
  { symbol: $r('sys.symbol.house'), symbolActive: $r('sys.symbol.house_fill'), label: '首页' },
  { symbol: $r('sys.symbol.map'), symbolActive: $r('sys.symbol.map'), label: '景点' },
  { symbol: $r('sys.symbol.fork_knife'), symbolActive: $r('sys.symbol.fork_knife'), label: '美食' },
  { symbol: $r('sys.symbol.person'), symbolActive: $r('sys.symbol.person_fill'), label: '我的' }
]

@Component
struct HomeTab {
  @State banners: BannerItem[] = []
  @State hotScenics: ScenicSpot[] = []
  @State hotFoods: Food[] = []
  @State articles: Article[] = []
  @State articleFilter: string = '全部'
  @State weather: WeatherInfo | null = null
  @State @Watch('onLocationCityChange') locationCity: string = ''
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State isRefreshing: boolean = false
  @Prop scrollOffset: number = 0
  onScroll?: (offset: number) => void
  private httpHelper: HttpHelper = HttpHelper.getInstance()
  private locationUtil: LocationUtil = LocationUtil.getInstance()
  private scroller: Scroller = new Scroller()

  /**
   * 定位城市变化时实时更新UI
   */
  onLocationCityChange() {
    // @Watch 确保locationCity变化时UI立即刷新
  }

  async aboutToAppear() {
    this.banners = await this.httpHelper.getBanners()
    const scenics = await this.httpHelper.getScenicList()
    this.hotScenics = scenics.filter((s: ScenicSpot) => s.isHot).slice(0, 4)
    const foods = await this.httpHelper.getFoodList()
    this.hotFoods = foods.filter((f: Food) => f.isHot).slice(0, 4)
    this.articles = (await this.httpHelper.getArticleList()).slice(0, 3)
    // 先用默认坐标加载天气（确保立即显示）
    this.weather = await this.httpHelper.getWeather()
    // 然后异步获取定位，定位成功后更新天气
    this.updateLocationAndWeather()
  }

  /**
   * 异步获取定位并更新天气（不阻塞页面加载）
   */
  async updateLocationAndWeather() {
    try {
      const location = await this.locationUtil.getCurrentLocation()
      this.locationCity = location.cityName
      this.weather = await this.httpHelper.getWeather(location.latitude, location.longitude)
    } catch (e) {
      // 定位失败，保持默认天气
    }
  }

  async refreshData() {
    this.isRefreshing = true
    try {
      this.banners = await this.httpHelper.getBanners()
      const scenics = await this.httpHelper.getScenicList()
      this.hotScenics = scenics.filter((s: ScenicSpot) => s.isHot).slice(0, 4)
      const foods = await this.httpHelper.getFoodList()
      this.hotFoods = foods.filter((f: Food) => f.isHot).slice(0, 4)
      this.articles = (await this.httpHelper.getArticleList()).slice(0, 3)
      // 刷新时清除缓存重新定位
      this.locationUtil.clearCache()
      const location = await this.locationUtil.getCurrentLocation()
      this.locationCity = location.cityName
      this.weather = await this.httpHelper.getWeather(location.latitude, location.longitude)
    } catch (e) {
      // 定位或天气失败时用默认坐标
      this.weather = await this.httpHelper.getWeather()
    }
    this.isRefreshing = false
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
    Scroll(this.scroller) {
      Column() {
        Stack() {
          Column()
            .width('100%')
            .height(200)
            .linearGradient({
              direction: GradientDirection.Bottom,
              colors: [[AppColors.GRADIENT_START, 0], [AppColors.GRADIENT_END, 1]]
            })
          Column() {
            Row() {
              Column() {
                Row() {
                  Text('汕头旅游')
                    .fontSize(AppSizes.FONT_XL)
                    .fontColor(AppColors.TEXT_WHITE)
                    .fontWeight(FontWeight.Bold)
                }
                if (this.weather) {
                  Row() {
                    if (this.locationCity) {
                      Row() {
                        SymbolGlyph($r('sys.symbol.pin'))
                          .fontSize(12)
                          .fontColor(['#CCFFFFFF'])
                        Text(this.locationCity)
                          .fontSize(AppSizes.FONT_XS)
                          .fontColor('#CCFFFFFF')
                          .margin({ left: 3 })
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                      }
                      .backgroundColor('#33FFFFFF')
                      .borderRadius(10)
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                      .margin({ right: AppSizes.SPACING_SM })
                    }
                    Text(`${this.weather.temp} · ${this.weather.description} · ${this.weather.humidity} · ${this.weather.windDir}`)
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor('#CCFFFFFF')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .width('100%')
                  .margin({ top: AppSizes.SPACING_XXS })
                  .alignItems(VerticalAlign.Center)
                }
              }
              .layoutWeight(1)
              Row() {
                SymbolGlyph($r('sys.symbol.heart'))
                  .fontSize(20)
                  .fontColor([AppColors.TEXT_WHITE])
                  .margin({ right: AppSizes.SPACING_MD })
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/FavoritePage' })
                  })
                SymbolGlyph($r('sys.symbol.bell'))
                  .fontSize(20)
                  .fontColor([AppColors.TEXT_WHITE])
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/NotificationPage' })
                  })
              }
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD, top: 48 })

            Row() {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(14)
                .fontColor(['#AAFFFFFF'])
                .margin({ left: AppSizes.SPACING_MD })
              Text('搜索景点、美食、攻略...')
                .fontSize(AppSizes.FONT_SM)
                .fontColor('#99FFFFFF')
                .margin({ left: AppSizes.SPACING_SM })
            }
            .width('80%')
            .height(36)
            .backgroundColor('#22FFFFFF')
            .borderRadius(18)
            .margin({ top: AppSizes.SPACING_LG })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              router.pushUrl({ url: 'pages/SearchPage' })
            })
          }
        }
        .width('100%')
        .alignContent(Alignment.TopStart)

        Column() {
          Row() {
            Column() {
              SymbolGlyph($r('sys.symbol.map'))
                .fontSize(24)
                .fontColor([AppColors.PRIMARY])
              Text('景点')
                .fontSize(AppSizes.FONT_SM)
                .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                .margin({ top: AppSizes.SPACING_XXS })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'scenic' } })
            })

            Column() {
              SymbolGlyph($r('sys.symbol.fork_knife'))
                .fontSize(24)
                .fontColor([AppColors.PRIMARY])
              Text('美食')
                .fontSize(AppSizes.FONT_SM)
                .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                .margin({ top: AppSizes.SPACING_XXS })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'food' } })
            })

            Column() {
              SymbolGlyph($r('sys.symbol.doc_text'))
                .fontSize(24)
                .fontColor([AppColors.PRIMARY])
              Text('攻略')
                .fontSize(AppSizes.FONT_SM)
                .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                .margin({ top: AppSizes.SPACING_XXS })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'article' } })
            })

            Column() {
              SymbolGlyph($r('sys.symbol.heart'))
                .fontSize(24)
                .fontColor([AppColors.PRIMARY])
              Text('收藏')
                .fontSize(AppSizes.FONT_SM)
                .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                .margin({ top: AppSizes.SPACING_XXS })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              router.pushUrl({ url: 'pages/FavoritePage' })
            })
          }
          .width('100%')
          .padding({ top: AppSizes.SPACING_XL, bottom: AppSizes.SPACING_MD })
        }
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
        .backgroundBlurStyle(BlurStyle.Thin)
        .borderRadius({ topLeft: AppSizes.RADIUS_XXL, topRight: AppSizes.RADIUS_XXL })
        .margin({ top: -24 })

        Column() {
          Row() {
            Text('热门推荐')
              .fontSize(AppSizes.FONT_XL)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
            Blank()
            Text('查看全部')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(AppColors.PRIMARY)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'scenic' } })
              })
          }
          .width('100%')

          Swiper() {
            ForEach(this.banners, (banner: BannerItem) => {
              Stack() {
                Image(ImageUtil.resolve(banner.image))
                  .width('100%')
                  .height(AppSizes.BANNER_HEIGHT)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(AppSizes.RADIUS_LG)
                  .alt($r('app.media.foreground'))
                Column()
                  .width('100%')
                  .height(AppSizes.BANNER_HEIGHT)
                  .borderRadius(AppSizes.RADIUS_LG)
                  .linearGradient({
                    direction: GradientDirection.Bottom,
                    colors: [['#00000000', 0.4], ['#66000000', 1]]
                  })
                Text(banner.title)
                  .fontSize(AppSizes.FONT_LG)
                  .fontColor(AppColors.TEXT_WHITE)
                  .fontWeight(FontWeight.Bold)
                  .padding({ left: AppSizes.SPACING_MD, bottom: AppSizes.SPACING_MD })
              }
              .width('100%')
              .height(AppSizes.BANNER_HEIGHT)
              .alignContent(Alignment.BottomStart)
              .onClick(() => {
                if (banner.linkType === 'scenic') {
                  router.pushUrl({ url: 'pages/ScenicDetailPage', params: { scenicId: banner.linkId } })
                } else if (banner.linkType === 'food') {
                  router.pushUrl({ url: 'pages/FoodDetailPage', params: { foodId: banner.linkId } })
                } else if (banner.linkType === 'article') {
                  router.pushUrl({ url: 'pages/ArticleDetailPage', params: { articleId: banner.linkId } })
                }
              })
            })
          }
          .width('100%')
          .height(AppSizes.BANNER_HEIGHT)
          .margin({ top: AppSizes.SPACING_MD })
          .autoPlay(true)
          .interval(4000)
          .indicator(true)
          .loop(true)
        }
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_LG })

        Column() {
          Row() {
            Text('精选景点')
              .fontSize(AppSizes.FONT_XL)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
            Blank()
            Text('更多')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(AppColors.PRIMARY)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'scenic' } })
              })
          }
          .width('100%')

          Scroll() {
            Row({ space: AppSizes.SPACING_MD }) {
              ForEach(this.hotScenics, (spot: ScenicSpot) => {
                Column() {
                  Stack() {
                    Image(ImageUtil.resolve(spot.images[0]))
                      .width(180)
                      .height(130)
                      .objectFit(ImageFit.Cover)
                      .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
                      .alt($r('app.media.foreground'))
                    Column()
                      .width(180)
                      .height(130)
                      .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
                      .linearGradient({
                        direction: GradientDirection.Bottom,
                        colors: [['#00000000', 0.5], ['#33000000', 1]]
                      })
                    if (spot.isHot) {
                      Text('HOT')
                        .fontSize(AppSizes.FONT_XS)
                        .fontColor(AppColors.TEXT_WHITE)
                        .backgroundColor(AppColors.PRIMARY)
                        .borderRadius({ topLeft: AppSizes.RADIUS_MD, bottomRight: AppSizes.RADIUS_MD })
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    }
                  }
                  .width(180)
                  .height(130)
                  .alignContent(Alignment.TopStart)

                  Column() {
                    Text(spot.name)
                      .fontSize(AppSizes.FONT_MD)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                      .fontWeight(FontWeight.Medium)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Row() {
                      SymbolGlyph($r('sys.symbol.star_fill'))
                        .fontSize(12)
                        .fontColor([AppColors.PRIMARY])
                      Text(spot.rating.toFixed(1))
                        .fontSize(AppSizes.FONT_XS)
                        .fontColor(AppColors.PRIMARY)
                        .margin({ left: 2 })
                      Text(spot.ticketPrice)
                        .fontSize(AppSizes.FONT_XS)
                        .fontColor(AppColors.PRIMARY)
                        .margin({ left: AppSizes.SPACING_SM })
                    }.margin({ top: AppSizes.SPACING_XXS })
                  }
                  .padding(AppSizes.SPACING_SM)
                  .alignItems(HorizontalAlign.Start)
                }
                .width(180)
                .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
                .borderRadius(AppSizes.RADIUS_MD)
                .shadow({ radius: 8, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/ScenicDetailPage', params: { scenicId: spot.id } })
                })
              })
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .margin({ top: AppSizes.SPACING_MD })
        }
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_XL })

        Column() {
          Row() {
            Text('人气美食')
              .fontSize(AppSizes.FONT_XL)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
            Blank()
            Text('更多')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(AppColors.PRIMARY)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'food' } })
              })
          }
          .width('100%')

          Column({ space: AppSizes.SPACING_MD }) {
            ForEach(this.hotFoods, (food: Food) => {
              Row() {
                Image(ImageUtil.resolve(food.images[0]))
                  .width(100).height(100)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(AppSizes.RADIUS_MD)
                  .alt($r('app.media.foreground'))
                Column() {
                  Text(food.name)
                    .fontSize(AppSizes.FONT_LG)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Medium)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(food.description)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: AppSizes.SPACING_XXS })
                  Row() {
                    SymbolGlyph($r('sys.symbol.star_fill'))
                      .fontSize(12)
                      .fontColor([AppColors.PRIMARY])
                    Text(food.rating.toFixed(1))
                      .fontSize(AppSizes.FONT_XS)
                      .fontColor(AppColors.PRIMARY)
                      .margin({ left: 2 })
                    Text(food.avgPrice)
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(AppColors.PRIMARY)
                      .fontWeight(FontWeight.Medium)
                      .margin({ left: AppSizes.SPACING_SM })
                  }.margin({ top: AppSizes.SPACING_XS })
                }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding(AppSizes.SPACING_SM)
              .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
              .borderRadius(AppSizes.RADIUS_MD)
              .shadow({ radius: 8, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/FoodDetailPage', params: { foodId: food.id } })
              })
            })
          }.margin({ top: AppSizes.SPACING_MD })
        }
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_XL })

        Column() {
          Row() {
            Text('旅游攻略')
              .fontSize(AppSizes.FONT_XL)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
            Blank()
            Text('更多')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(AppColors.PRIMARY)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SearchPage', params: { tab: 'article' } })
              })
          }
          .width('100%')

          // 分类标签
          Row({ space: AppSizes.SPACING_SM }) {
            ForEach(['全部', '旅游攻略', '交通指南', '住宿推荐', '文化介绍'], (tag: string) => {
              Text(tag)
                .fontSize(AppSizes.FONT_SM)
                .fontColor(this.articleFilter === tag ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
                .backgroundColor(this.articleFilter === tag ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
                .borderRadius(AppSizes.RADIUS_FULL)
                .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                .onClick(() => { this.articleFilter = tag })
            })
          }
          .width('100%')
          .margin({ top: AppSizes.SPACING_SM })

          Column({ space: AppSizes.SPACING_MD }) {
            ForEach(this.articleFilter === '全部' ? this.articles : this.articles.filter((a: Article) => a.category === this.articleFilter), (article: Article) => {
              Column() {
                Image(ImageUtil.resolve(article.coverImage))
                  .width('100%').height(120)
                  .objectFit(ImageFit.Cover)
                  .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
                  .alt($r('app.media.foreground'))
                Column() {
                  Text(article.title)
                    .fontSize(AppSizes.FONT_MD)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Medium)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row() {
                    Text(article.category)
                      .fontSize(AppSizes.FONT_XS)
                      .fontColor(AppColors.PRIMARY)
                      .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                      .borderRadius(AppSizes.RADIUS_XS)
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    Text(article.author)
                      .fontSize(AppSizes.FONT_XS)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .margin({ left: AppSizes.SPACING_SM })
                    Text(`${article.readCount}阅读`)
                      .fontSize(AppSizes.FONT_XS)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .margin({ left: AppSizes.SPACING_SM })
                  }.margin({ top: AppSizes.SPACING_XS })
                }.padding(AppSizes.SPACING_SM).alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
              .borderRadius(AppSizes.RADIUS_MD)
              .shadow({ radius: 8, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/ArticleDetailPage', params: { articleId: article.id } })
              })
            })
          }.margin({ top: AppSizes.SPACING_MD })
        }
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_XL, bottom: AppSizes.SPACING_XXL })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
    .scrollBar(BarState.Auto)
    .onScroll(() => {
      const offset = this.scroller.currentOffset().yOffset
      if (this.onScroll) {
        this.onScroll(offset)
      }
    })
    }
    .onRefreshing(() => {
      this.refreshData()
    })
  }
}

@Component
struct ScenicTab {
  @State scenicList: ScenicSpot[] = []
  @State filteredList: ScenicSpot[] = []
  @State searchKeyword: string = ''
  @State selectedCategory: string = '全部'
  @State selectedArea: string = '全部'
  @State isRefreshing: boolean = false
  @Prop scrollOffset: number = 0
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onScroll?: (offset: number) => void
  private httpHelper: HttpHelper = HttpHelper.getInstance()
  private scroller: Scroller = new Scroller()

  async aboutToAppear() {
    this.scenicList = await this.httpHelper.getScenicList()
    this.filterList()
  }

  async refreshData() {
    this.isRefreshing = true
    this.scenicList = await this.httpHelper.getScenicList()
    this.filterList()
    this.isRefreshing = false
  }

  filterList() {
    let result = this.scenicList
    if (this.searchKeyword) {
      result = result.filter((s: ScenicSpot) => s.name.includes(this.searchKeyword) || s.description.includes(this.searchKeyword))
    }
    if (this.selectedCategory !== '全部') {
      result = result.filter((s: ScenicSpot) => s.category === this.selectedCategory)
    }
    if (this.selectedArea !== '全部') {
      result = result.filter((s: ScenicSpot) => s.area === this.selectedArea)
    }
    this.filteredList = result
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
    Column() {
      Stack() {
        Column()
          .width('100%')
          .height(56)
          .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
          .backgroundBlurStyle(BlurStyle.Thin)
          .opacity(Math.min(1, this.scrollOffset / 50))
        Row() {
          Text('景点')
            .fontSize(AppSizes.FONT_XL)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .height(56)
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')

      Row() {
        SymbolGlyph($r('sys.symbol.magnifyingglass'))
          .fontSize(16)
          .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
          .margin({ left: AppSizes.SPACING_MD })
        TextInput({ placeholder: '搜索景点...', text: this.searchKeyword })
          .layoutWeight(1).height(AppSizes.SEARCH_HEIGHT).fontSize(AppSizes.FONT_MD)
          .borderRadius(AppSizes.RADIUS_FULL)
          .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
          .padding({ left: AppSizes.SPACING_SM })
          .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
          .onChange((value: string) => { this.searchKeyword = value; this.filterList() })
      }
      .width('80%')
      .height(AppSizes.SEARCH_HEIGHT + AppSizes.SPACING_SM)
      .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
      .borderRadius(AppSizes.RADIUS_FULL)
      .margin({ top: AppSizes.SPACING_MD })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Row({ space: AppSizes.SPACING_SM }) {
          ForEach(scenicCategories, (category: string) => {
            Text(category)
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.selectedCategory === category ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
              .backgroundColor(this.selectedCategory === category ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
              .borderRadius(AppSizes.RADIUS_FULL)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => { this.selectedCategory = category; this.filterList() })
          })
        }.padding({ left: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
      }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)

      Scroll() {
        Row({ space: AppSizes.SPACING_SM }) {
          ForEach(scenicAreas, (area: string) => {
            Text(area)
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.selectedArea === area ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
              .backgroundColor(this.selectedArea === area ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
              .borderRadius(AppSizes.RADIUS_FULL)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => { this.selectedArea = area; this.filterList() })
          })
        }.padding({ left: AppSizes.SPACING_LG, top: AppSizes.SPACING_XS })
      }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)

      if (this.filteredList.length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.magnifyingglass'))
            .fontSize(40)
            .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
          Text('暂无匹配的景点')
            .fontSize(AppSizes.FONT_LG)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
            .margin({ top: AppSizes.SPACING_MD })
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: AppSizes.SPACING_MD }) {
          ForEach(this.filteredList, (spot: ScenicSpot) => {
            ListItem() {
              Row() {
                Image(ImageUtil.resolve(spot.images[0])).width(110).height(110).objectFit(ImageFit.Cover)
                  .borderRadius(AppSizes.RADIUS_MD).alt($r('app.media.foreground'))
                Column() {
                  Text(spot.name).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(spot.category + ' · ' + spot.area).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY)
                    .margin({ top: AppSizes.SPACING_XXS })
                  Text(spot.description).fontSize(AppSizes.FONT_SM).fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                    .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).margin({ top: AppSizes.SPACING_XXS })
                  Row() {
                    SymbolGlyph($r('sys.symbol.star_fill')).fontSize(12).fontColor([AppColors.PRIMARY])
                    Text(spot.rating.toFixed(1)).fontSize(AppSizes.FONT_XS).fontColor(AppColors.PRIMARY).margin({ left: 2 })
                    Text(spot.ticketPrice).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY)
                      .fontWeight(FontWeight.Medium).margin({ left: AppSizes.SPACING_SM })
                  }.margin({ top: AppSizes.SPACING_XS })
                }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
              }
              .width('100%').padding(AppSizes.SPACING_SM)
              .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
              .borderRadius(AppSizes.RADIUS_MD)
              .shadow({ radius: 4, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
              .onClick(() => { router.pushUrl({ url: 'pages/ScenicDetailPage', params: { scenicId: spot.id } }) })
            }
          })
        }.layoutWeight(1).padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_SM })
      }
    }.width('100%').height('100%').backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND).alignItems(HorizontalAlign.Center)
    }
    .onRefreshing(() => {
      this.refreshData()
    })
  }
}

@Component
struct FoodTab {
  @State foodList: Food[] = []
  @State filteredList: Food[] = []
  @State searchKeyword: string = ''
  @State selectedCategory: string = '全部'
  @State isRefreshing: boolean = false
  @Prop scrollOffset: number = 0
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onScroll?: (offset: number) => void
  private httpHelper: HttpHelper = HttpHelper.getInstance()
  private scroller: Scroller = new Scroller()

  async aboutToAppear() {
    this.foodList = await this.httpHelper.getFoodList()
    this.filterList()
  }

  async refreshData() {
    this.isRefreshing = true
    this.foodList = await this.httpHelper.getFoodList()
    this.filterList()
    this.isRefreshing = false
  }

  filterList() {
    let result = this.foodList
    if (this.searchKeyword) {
      result = result.filter((f: Food) => f.name.includes(this.searchKeyword) || f.description.includes(this.searchKeyword))
    }
    if (this.selectedCategory !== '全部') {
      result = result.filter((f: Food) => f.category === this.selectedCategory)
    }
    this.filteredList = result
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
    Column() {
      Stack() {
        Column()
          .width('100%')
          .height(56)
          .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
          .backgroundBlurStyle(BlurStyle.Thin)
          .opacity(Math.min(1, this.scrollOffset / 50))
        Row() {
          Text('美食')
            .fontSize(AppSizes.FONT_XL)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .height(56)
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')

      Row() {
        SymbolGlyph($r('sys.symbol.magnifyingglass'))
          .fontSize(16)
          .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
          .margin({ left: AppSizes.SPACING_MD })
        TextInput({ placeholder: '搜索美食...', text: this.searchKeyword })
          .layoutWeight(1).height(AppSizes.SEARCH_HEIGHT).fontSize(AppSizes.FONT_MD)
          .borderRadius(AppSizes.RADIUS_FULL)
          .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
          .padding({ left: AppSizes.SPACING_SM })
          .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
          .onChange((value: string) => { this.searchKeyword = value; this.filterList() })
      }
      .width('80%')
      .height(AppSizes.SEARCH_HEIGHT + AppSizes.SPACING_SM)
      .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
      .borderRadius(AppSizes.RADIUS_FULL)
      .margin({ top: AppSizes.SPACING_MD })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Row({ space: AppSizes.SPACING_SM }) {
          ForEach(foodCategories, (category: string) => {
            Text(category)
              .fontSize(AppSizes.FONT_SM)
              .fontColor(this.selectedCategory === category ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY))
              .backgroundColor(this.selectedCategory === category ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG))
              .borderRadius(AppSizes.RADIUS_FULL)
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick(() => { this.selectedCategory = category; this.filterList() })
          })
        }.padding({ left: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
      }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)

      if (this.filteredList.length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.magnifyingglass'))
            .fontSize(40)
            .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
          Text('暂无匹配的美食')
            .fontSize(AppSizes.FONT_LG)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
            .margin({ top: AppSizes.SPACING_MD })
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: AppSizes.SPACING_MD }) {
          ForEach(this.filteredList, (food: Food) => {
            ListItem() {
              Row() {
                Image(ImageUtil.resolve(food.images[0])).width(100).height(100).objectFit(ImageFit.Cover)
                  .borderRadius(AppSizes.RADIUS_MD).alt($r('app.media.foreground'))
                Column() {
                  Text(food.name).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Medium).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(food.category).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY).margin({ top: AppSizes.SPACING_XXS })
                  Text(food.description).fontSize(AppSizes.FONT_SM).fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                    .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).margin({ top: AppSizes.SPACING_XXS })
                  Row() {
                    SymbolGlyph($r('sys.symbol.star_fill')).fontSize(12).fontColor([AppColors.PRIMARY])
                    Text(food.rating.toFixed(1)).fontSize(AppSizes.FONT_XS).fontColor(AppColors.PRIMARY).margin({ left: 2 })
                    Text(food.avgPrice).fontSize(AppSizes.FONT_SM).fontColor(AppColors.PRIMARY)
                      .fontWeight(FontWeight.Medium).margin({ left: AppSizes.SPACING_SM })
                  }.margin({ top: AppSizes.SPACING_XS })
                }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
              }
              .width('100%').padding(AppSizes.SPACING_SM)
              .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
              .borderRadius(AppSizes.RADIUS_MD)
              .shadow({ radius: 4, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
              .onClick(() => { router.pushUrl({ url: 'pages/FoodDetailPage', params: { foodId: food.id } }) })
            }
          })
        }.layoutWeight(1).padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_SM })
      }
    }.width('100%').height('100%').backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND).alignItems(HorizontalAlign.Center)
    }
    .onRefreshing(() => {
      this.refreshData()
    })
  }
}

@Component
struct ProfileTab {
  @State isLoggedIn: boolean = false
  @State userName: string = ''
  @StorageLink('currentUserNickName') nickName: string = ''
  @StorageLink('currentUserAvatar') avatarPath: string = ''
  @Prop scrollOffset: number = 0
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onScroll?: (offset: number) => void
  private prefHelper: PreferencesHelper = PreferencesHelper.getInstance()
  private rdbHelper: RdbHelper = RdbHelper.getInstance()
  private scroller: Scroller = new Scroller()

  async aboutToAppear() {
    this.isLoggedIn = await this.prefHelper.isLoggedIn()
    if (this.isLoggedIn) {
      this.userName = await this.prefHelper.getUserName()
      const userId = await this.prefHelper.getUserId()
      const nick = await this.rdbHelper.getUserNickName(userId)
      // 同步到AppStorage，确保@StorageLink生效
      AppStorage.setOrCreate('currentUserNickName', nick)
      // 加载头像
      const avatar = await this.rdbHelper.getUserAvatar(userId)
      if (avatar) {
        AppStorage.setOrCreate('currentUserAvatar', avatar)
      }
    }
  }

  build() {
    Scroll(this.scroller) {
      Column() {
        Column() {
          Stack() {
            if (this.avatarPath) {
              Image('file://' + this.avatarPath)
                .width(AppSizes.AVATAR_SIZE).height(AppSizes.AVATAR_SIZE).borderRadius(AppSizes.RADIUS_FULL)
                .objectFit(ImageFit.Cover)
            } else {
              Column().width(AppSizes.AVATAR_SIZE).height(AppSizes.AVATAR_SIZE).borderRadius(AppSizes.RADIUS_FULL)
                .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
              Text(this.isLoggedIn ? this.nickName.charAt(0) : '?')
                .fontSize(28).fontColor(AppColors.PRIMARY).fontWeight(FontWeight.Bold)
            }
          }
          Text(this.isLoggedIn ? this.nickName : '未登录')
            .fontSize(AppSizes.FONT_XL).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY).fontWeight(FontWeight.Bold).margin({ top: AppSizes.SPACING_MD })
          Text(this.isLoggedIn ? this.userName : '点击登录享受更多功能')
            .fontSize(AppSizes.FONT_SM).fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY).margin({ top: AppSizes.SPACING_XXS })
          if (!this.isLoggedIn) {
            Button('登录 / 注册')
              .height(AppSizes.BUTTON_HEIGHT).fontSize(AppSizes.FONT_MD).fontColor(AppColors.TEXT_WHITE)
              .backgroundColor(AppColors.PRIMARY).borderRadius(AppSizes.RADIUS_SM)
              .margin({ top: AppSizes.SPACING_LG })
              .onClick(() => { router.pushUrl({ url: 'pages/LoginPage' }) })
          }
        }
        .width('100%')
        .padding({ top: AppSizes.SPACING_XXXL, bottom: AppSizes.SPACING_XL })
        .alignItems(HorizontalAlign.Center)
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)

        Column() {
          this.MenuItemBuilder($r('sys.symbol.heart'), '我的收藏', () => {
            if (this.isLoggedIn) { router.pushUrl({ url: 'pages/FavoritePage' }) } else { router.pushUrl({ url: 'pages/LoginPage' }) }
          })
          Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
          this.MenuItemBuilder($r('sys.symbol.magnifyingglass'), '搜索发现', () => {
            router.pushUrl({ url: 'pages/SearchPage' })
          })
          Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
          this.MenuItemBuilder($r('sys.symbol.clock'), '浏览历史', () => {
            if (this.isLoggedIn) { router.pushUrl({ url: 'pages/FavoritePage', params: { tab: 'history' } }) } else { router.pushUrl({ url: 'pages/LoginPage' }) }
          })
          Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
          this.MenuItemBuilder($r('sys.symbol.gearshape'), '账号设置', () => {
            if (this.isLoggedIn) { router.pushUrl({ url: 'pages/SettingsPage' }) } else { router.pushUrl({ url: 'pages/LoginPage' }) }
          })
          Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
          this.MenuItemBuilder($r('sys.symbol.ellipsis_bubble'), '意见反馈', () => {
            promptAction.showToast({ message: '感谢您的反馈！' })
          })
          Divider().margin({ left: 52 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
          this.MenuItemBuilder($r('sys.symbol.info_circle'), '关于我们', () => {
            promptAction.showToast({ message: '汕头旅游 v1.0.0' })
          })
        }
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
        .borderRadius(AppSizes.RADIUS_LG)
        .margin({ top: AppSizes.SPACING_MD, left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG })
        .padding({ top: AppSizes.SPACING_SM, bottom: AppSizes.SPACING_SM })

        if (this.isLoggedIn) {
          Button('退出登录')
            .width('90%').height(AppSizes.BUTTON_HEIGHT_LG).fontSize(AppSizes.FONT_LG).fontColor(AppColors.DANGER)
            .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG).borderRadius(AppSizes.RADIUS_SM)
            .margin({ top: AppSizes.SPACING_XXL })
            .onClick(async () => {
              await this.prefHelper.clearLoginState()
              promptAction.showToast({ message: '已退出登录' })
              router.replaceUrl({ url: 'pages/LoginPage' })
            })
        }
      }.padding({ bottom: AppSizes.SPACING_XXXL })
    }.width('100%').height('100%').backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND).scrollBar(BarState.Auto)
    .onScroll(() => {
      const offset = this.scroller.currentOffset().yOffset
      if (this.onScroll) {
        this.onScroll(offset)
      }
    })
  }

  @Builder
  MenuItemBuilder(icon: Resource, title: string, action: () => void) {
    Row() {
      SymbolGlyph(icon)
        .fontSize(20)
        .fontColor([AppColors.PRIMARY])
      Text(title).fontSize(AppSizes.FONT_LG).fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
        .margin({ left: AppSizes.SPACING_MD }).layoutWeight(1)
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(16)
        .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
    }.width('100%').height(52).padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD }).onClick(action)
  }
}

@Entry
@Component
struct HomePage {
  @State currentIndex: number = 0
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State dockOpacity: number = 1.0
  @State homeScrollOffset: number = 0
  @State scenicScrollOffset: number = 0
  @State foodScrollOffset: number = 0
  @State profileScrollOffset: number = 0
  private tabsController: TabsController = new TabsController()

  build() {
    Stack() {
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        TabContent() {
          HomeTab({
            scrollOffset: this.homeScrollOffset,
            onScroll: (offset: number) => {
              this.homeScrollOffset = offset
              this.dockOpacity = offset > Constants.SCROLL_BLUR_THRESHOLD ? 0.85 : 1.0
            }
          })
        }.tabBar('')
        TabContent() {
          ScenicTab({
            scrollOffset: this.scenicScrollOffset,
            onScroll: (offset: number) => {
              this.scenicScrollOffset = offset
              this.dockOpacity = offset > Constants.SCROLL_BLUR_THRESHOLD ? 0.85 : 1.0
            }
          })
        }.tabBar('')
        TabContent() {
          FoodTab({
            scrollOffset: this.foodScrollOffset,
            onScroll: (offset: number) => {
              this.foodScrollOffset = offset
              this.dockOpacity = offset > Constants.SCROLL_BLUR_THRESHOLD ? 0.85 : 1.0
            }
          })
        }.tabBar('')
        TabContent() {
          ProfileTab({
            scrollOffset: this.profileScrollOffset,
            onScroll: (offset: number) => {
              this.profileScrollOffset = offset
              this.dockOpacity = offset > Constants.SCROLL_BLUR_THRESHOLD ? 0.85 : 1.0
            }
          })
        }.tabBar('')
      }
      .scrollable(true)
      .barHeight(0)
      .onChange((index: number) => {
        this.currentIndex = index
      })

      Column() {
        Blank()
        FloatingDock({
          items: dockItems,
          currentIndex: this.currentIndex,
          scrollOpacity: this.dockOpacity,
          onTabChange: (index: number) => {
            this.currentIndex = index
            this.tabsController.changeIndex(index)
          }
        })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.End)
      .alignItems(HorizontalAlign.Center)
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
  }
}
