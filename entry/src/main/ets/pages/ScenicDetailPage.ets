import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { Constants } from '../common/Constants'
import { Comment } from '../model/Common'
import { ScenicSpot } from '../model/ScenicSpot'
import { HttpHelper } from '../utils/HttpHelper'
import { PreferencesHelper } from '../utils/PreferencesHelper'
import { RdbHelper } from '../utils/RdbHelper'
import { BackButton } from '../components/GlassPanel'
import { ImageUtil } from '../utils/ImageUtil'
import { NavigationUtil } from '../utils/NavigationUtil'

@Entry
@Component
struct ScenicDetailPage {
  @State scenic: ScenicSpot | null = null
  @State isFavorited: boolean = false
  @State isLoading: boolean = true
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State currentImageIndex: number = 0
  @State scrollOffset: number = 0
  @State comments: Comment[] = []
  @State commentCount: number = 0
  @State commentText: string = ''
  @State showCommentInput: boolean = false
  private scenicId: number = 0
  private httpHelper: HttpHelper = HttpHelper.getInstance()
  private prefHelper: PreferencesHelper = PreferencesHelper.getInstance()
  private rdbHelper: RdbHelper = RdbHelper.getInstance()
  private videoController: VideoController = new VideoController()
  private scroller: Scroller = new Scroller()

  async aboutToAppear() {
    const params = router.getParams() as Record<string, number>
    if (params) {
      this.scenicId = params.scenicId as number
    }
    this.scenic = await this.httpHelper.getScenicDetail(this.scenicId)
    const isLoggedIn = await this.prefHelper.isLoggedIn()
    if (isLoggedIn && this.scenic) {
      const userId = await this.prefHelper.getUserId()
      this.isFavorited = await this.rdbHelper.isFavorite(userId, Constants.FAVORITE_TYPE_SCENIC, this.scenicId)
      await this.rdbHelper.addHistory(userId, Constants.FAVORITE_TYPE_SCENIC, this.scenicId, this.scenic.name, this.scenic.images[0])
      this.comments = await this.rdbHelper.getComments('scenic', this.scenicId)
      this.commentCount = this.comments.length
    }
    this.isLoading = false
  }

  async toggleFavorite() {
    const isLoggedIn = await this.prefHelper.isLoggedIn()
    if (!isLoggedIn) {
      promptAction.showToast({ message: '请先登录' })
      router.pushUrl({ url: 'pages/LoginPage' })
      return
    }
    const userId = await this.prefHelper.getUserId()
    if (this.isFavorited) {
      await this.rdbHelper.removeFavorite(userId, Constants.FAVORITE_TYPE_SCENIC, this.scenicId)
      this.isFavorited = false
      promptAction.showToast({ message: '已取消收藏' })
    } else {
      if (this.scenic) {
        await this.rdbHelper.addFavorite(userId, Constants.FAVORITE_TYPE_SCENIC, this.scenicId, this.scenic.name, this.scenic.images[0])
        this.isFavorited = true
        promptAction.showToast({ message: '收藏成功' })
      }
    }
  }

  async submitComment() {
    const isLoggedIn = await this.prefHelper.isLoggedIn()
    if (!isLoggedIn) {
      promptAction.showToast({ message: '请先登录' })
      router.pushUrl({ url: 'pages/LoginPage' })
      return
    }
    if (this.commentText.trim() === '') {
      promptAction.showToast({ message: '请输入评论内容' })
      return
    }
    const userId = await this.prefHelper.getUserId()
    const nickName = await this.rdbHelper.getUserNickName(userId)
    const success = await this.rdbHelper.addComment(userId, 'scenic', this.scenicId, this.commentText.trim(), nickName)
    if (success) {
      promptAction.showToast({ message: '评论成功' })
      this.commentText = ''
      this.showCommentInput = false
      this.comments = await this.rdbHelper.getComments('scenic', this.scenicId)
      this.commentCount = this.comments.length
    }
  }

  handleShare() {
    promptAction.showToast({ message: '分享功能开发中' })
  }

  async handleNavigate(): Promise<void> {
    if (!this.scenic) return
    await NavigationUtil.navigate(this.scenic.name,
      this.scenic.latitude, this.scenic.longitude, this.scenic.address)
  }

  private formatCommentTime(timeStr: string): string {
    const time = parseInt(timeStr)
    if (isNaN(time)) return ''
    const now = Date.now()
    const diff = now - time
    if (diff < 60000) return '刚刚'
    if (diff < 3600000) return `${Math.floor(diff / 60000)}分钟前`
    if (diff < 86400000) return `${Math.floor(diff / 3600000)}小时前`
    return `${Math.floor(diff / 86400000)}天前`
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(48)
              .height(48)
              .color(AppColors.PRIMARY)
            Text('加载中...')
              .fontSize(AppSizes.FONT_MD)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
              .margin({ top: AppSizes.SPACING_MD })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.scenic) {
          Scroll(this.scroller) {
            Column() {
              Stack() {
                Swiper() {
                  ForEach(ImageUtil.resolveArray(this.scenic.images), (imgSrc: string | Resource, index: number) => {
                    Image(imgSrc)
                      .width('100%')
                      .height(280)
                      .objectFit(ImageFit.Cover)
                      .alt($r('app.media.foreground'))
                      .onClick(() => {
                        router.pushUrl({
                          url: 'pages/ImagePreviewPage',
                          params: { images: this.scenic?.images, currentIndex: index }
                        })
                      })
                  })
                }
                .width('100%')
                .height(280)
                .autoPlay(true)
                .interval(3000)
                .indicator(true)
                .onChange((index: number) => {
                  this.currentImageIndex = index
                })

                Column()
                  .width('100%')
                  .height(80)
                  .linearGradient({
                    direction: GradientDirection.Bottom,
                    colors: [['#00000000', 0], ['#00000044', 1]]
                  })
              }
              .width('100%')
              .height(280)

              Column() {
                Text(this.scenic.name)
                  .fontSize(AppSizes.FONT_TITLE)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                  .fontWeight(FontWeight.Bold)

                Row() {
                  Text('★')
                    .fontSize(AppSizes.FONT_MD)
                    .fontColor(AppColors.PRIMARY)
                  Text(this.scenic.rating.toFixed(1))
                    .fontSize(AppSizes.FONT_MD)
                    .fontColor(AppColors.PRIMARY)
                    .fontWeight(FontWeight.Bold)
                    .margin({ left: 4 })
                  Text(this.scenic.category)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(AppColors.PRIMARY)
                    .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    .borderRadius(AppSizes.RADIUS_XS)
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .margin({ left: AppSizes.SPACING_SM })
                  Text(this.scenic.area)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(AppColors.PRIMARY)
                    .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    .borderRadius(AppSizes.RADIUS_XS)
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .margin({ left: AppSizes.SPACING_XS })
                }
                .margin({ top: AppSizes.SPACING_SM })
              }
              .width('100%')
              .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_LG })
              .alignItems(HorizontalAlign.Start)

              if (this.scenic.videoUrl) {
                Column() {
                  Text('视频介绍')
                    .fontSize(AppSizes.FONT_LG)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Bold)
                    .margin({ bottom: AppSizes.SPACING_SM })
                  Video({
                    src: this.scenic.videoUrl,
                    previewUri: this.scenic.images[0],
                    controller: this.videoController
                  })
                    .width('100%')
                    .height(200)
                    .autoPlay(false)
                    .controls(true)
                    .borderRadius(AppSizes.RADIUS_MD)
                }
                .width('100%')
                .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
                .alignItems(HorizontalAlign.Start)
              }

              Column() {
                Text('景点介绍')
                  .fontSize(AppSizes.FONT_LG)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                  .fontWeight(FontWeight.Bold)
                Text(this.scenic.detail)
                  .fontSize(AppSizes.FONT_MD)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                  .lineHeight(24)
                  .margin({ top: AppSizes.SPACING_SM })
              }
              .width('100%')
              .padding(AppSizes.SPACING_LG)
              .alignItems(HorizontalAlign.Start)

              Column() {
                Row() {
                  Stack() {
                    Column()
                      .width(36)
                      .height(36)
                      .borderRadius(AppSizes.RADIUS_SM)
                      .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    SymbolGlyph($r('sys.symbol.pin'))
                      .fontSize(18)
                  }
                  Column() {
                    Text('地址')
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    Text(this.scenic.address)
                      .fontSize(AppSizes.FONT_MD)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                      .margin({ top: 2 })
                  }
                  .margin({ left: AppSizes.SPACING_MD })
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width('100%')
                .height(56)
                .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })

                Divider().margin({ left: 60 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)

                Row() {
                  Stack() {
                    Column()
                      .width(36)
                      .height(36)
                      .borderRadius(AppSizes.RADIUS_SM)
                      .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    SymbolGlyph($r('sys.symbol.clock'))
                      .fontSize(18)
                  }
                  Column() {
                    Text('开放时间')
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    Text(this.scenic.openTime)
                      .fontSize(AppSizes.FONT_MD)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                      .margin({ top: 2 })
                  }
                  .margin({ left: AppSizes.SPACING_MD })
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width('100%')
                .height(56)
                .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })

                Divider().margin({ left: 60 }).color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)

                Row() {
                  Stack() {
                    Column()
                      .width(36)
                      .height(36)
                      .borderRadius(AppSizes.RADIUS_SM)
                      .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    SymbolGlyph($r('sys.symbol.bookmark'))
                      .fontSize(18)
                  }
                  Column() {
                    Text('门票价格')
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    Text(this.scenic.ticketPrice)
                      .fontSize(AppSizes.FONT_MD)
                      .fontColor(AppColors.PRIMARY)
                      .fontWeight(FontWeight.Bold)
                      .margin({ top: 2 })
                  }
                  .margin({ left: AppSizes.SPACING_MD })
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width('100%')
                .height(56)
                .padding({ left: AppSizes.SPACING_MD, right: AppSizes.SPACING_MD })
              }
              .width('100%')
              .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
              .backgroundBlurStyle(BlurStyle.Thin)
              .borderRadius(AppSizes.RADIUS_LG)
              .border({ width: 0.5, color: this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER })
              .margin({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, bottom: AppSizes.SPACING_LG })
              .shadow({ radius: 4, color: '#0A1A2E08', offsetX: 0, offsetY: 1 })

              Column() {
                Row() {
                  Text('用户评价')
                    .fontSize(AppSizes.FONT_LG)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Bold)
                  Blank()
                  Text(`${this.commentCount}条评论`)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                }
                .width('100%')

                if (this.comments.length === 0) {
                  Column() {
                    SymbolGlyph($r('sys.symbol.ellipsis_bubble'))
                      .fontSize(32)
                      .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                    Text('暂无评论，快来抢沙发')
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .margin({ top: AppSizes.SPACING_SM })
                  }
                  .width('100%')
                  .padding(AppSizes.SPACING_XL)
                  .alignItems(HorizontalAlign.Center)
                } else {
                  Column({ space: AppSizes.SPACING_MD }) {
                    ForEach(this.comments, (comment: Comment) => {
                      Row() {
                        Stack() {
                          Column()
                            .width(36)
                            .height(36)
                            .borderRadius(AppSizes.RADIUS_FULL)
                            .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                          Text(comment.nickName.charAt(0))
                            .fontSize(AppSizes.FONT_MD)
                            .fontColor(AppColors.PRIMARY)
                            .fontWeight(FontWeight.Bold)
                        }
                        Column() {
                          Text(comment.nickName)
                            .fontSize(AppSizes.FONT_SM)
                            .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                            .fontWeight(FontWeight.Medium)
                          Text(comment.content)
                            .fontSize(AppSizes.FONT_MD)
                            .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                            .margin({ top: AppSizes.SPACING_XXS })
                          Text(this.formatCommentTime(comment.createTime))
                            .fontSize(AppSizes.FONT_XS)
                            .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                            .margin({ top: AppSizes.SPACING_XXS })
                        }
                        .layoutWeight(1)
                        .margin({ left: AppSizes.SPACING_MD })
                        .alignItems(HorizontalAlign.Start)
                      }
                      .width('100%')
                    })
                  }
                  .width('100%')
                  .margin({ top: AppSizes.SPACING_MD })
                }

                Button('写评论')
                  .width('100%')
                  .height(AppSizes.BUTTON_HEIGHT)
                  .fontSize(AppSizes.FONT_MD)
                  .fontColor(AppColors.PRIMARY)
                  .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                  .borderRadius(AppSizes.RADIUS_SM)
                  .margin({ top: AppSizes.SPACING_MD })
                  .onClick(() => {
                    this.showCommentInput = !this.showCommentInput
                  })

                if (this.showCommentInput) {
                  Row() {
                    TextInput({ placeholder: '写下你的评价...', text: this.commentText })
                      .layoutWeight(1)
                      .height(AppSizes.BUTTON_HEIGHT)
                      .fontSize(AppSizes.FONT_MD)
                      .borderRadius(AppSizes.RADIUS_SM)
                      .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
                      .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .onChange((value: string) => { this.commentText = value })
                    Button('发送')
                      .height(AppSizes.BUTTON_HEIGHT)
                      .fontSize(AppSizes.FONT_MD)
                      .fontColor(AppColors.TEXT_WHITE)
                      .backgroundColor(AppColors.PRIMARY)
                      .borderRadius(AppSizes.RADIUS_SM)
                      .margin({ left: AppSizes.SPACING_SM })
                      .onClick(() => this.submitComment())
                  }
                  .width('100%')
                  .margin({ top: AppSizes.SPACING_SM })
                }
              }
              .width('100%')
              .padding(AppSizes.SPACING_LG)
              .alignItems(HorizontalAlign.Start)

              Column()
                .height(80)
            }
          }
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
          .onScroll(() => {
            this.scrollOffset = this.scroller.currentOffset().yOffset
          })
        }

        Row() {
          Row() {
            Stack() {
              Column()
                .width(AppSizes.BUTTON_HEIGHT)
                .height(AppSizes.BUTTON_HEIGHT)
                .borderRadius(AppSizes.RADIUS_FULL)
                .backgroundColor(this.isFavorited ? AppColors.PRIMARY : (this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND))
              SymbolGlyph($r('sys.symbol.heart'))
                .fontSize(20)
                .fontColor([this.isFavorited ? AppColors.TEXT_WHITE : (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)])
            }
            .onClick(() => this.toggleFavorite())
          }
          .margin({ right: AppSizes.SPACING_MD })

          Button(this.isFavorited ? '已收藏' : '立即收藏')
            .layoutWeight(1)
            .height(AppSizes.BUTTON_HEIGHT_LG)
            .fontSize(AppSizes.FONT_LG)
            .fontColor(this.isFavorited ? (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT) : AppColors.TEXT_WHITE)
            .backgroundColor(this.isFavorited ? AppColors.PRIMARY_DISABLED : AppColors.PRIMARY)
            .borderRadius(AppSizes.RADIUS_MD)
            .onClick(() => this.toggleFavorite())

          // 导航按钮
          Row() {
            SymbolGlyph($r('sys.symbol.pin'))
              .fontSize(16)
              .fontColor([AppColors.TEXT_WHITE])
            Text('导航')
              .fontSize(AppSizes.FONT_SM)
              .fontColor(AppColors.TEXT_WHITE)
              .margin({ left: 4 })
          }
          .height(AppSizes.BUTTON_HEIGHT_LG)
          .padding({ left: 12, right: 12 })
          .backgroundColor('#4CAF50')
          .borderRadius(AppSizes.RADIUS_MD)
          .margin({ left: AppSizes.SPACING_SM })
          .onClick(() => this.handleNavigate())

          Button('分享')
            .width(80)
            .height(AppSizes.BUTTON_HEIGHT_LG)
            .fontSize(AppSizes.FONT_MD)
            .fontColor(AppColors.TEXT_WHITE)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppSizes.RADIUS_MD)
            .margin({ left: AppSizes.SPACING_SM })
            .onClick(() => this.handleShare())
        }
        .width('100%')
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_SM, bottom: AppSizes.SPACING_SM })
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
        .backgroundBlurStyle(BlurStyle.Thin)
        .shadow({ radius: 8, color: '#0A1A2E0D', offsetX: 0, offsetY: -2 })
      }
      .width('100%')
      .height('100%')

      BackButton({ lightMode: this.scrollOffset < 50 })
        .position({ x: AppSizes.SPACING_MD, y: AppSizes.SAFE_AREA_TOP + AppSizes.SPACING_SM })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
    .transition(TransitionEffect.OPACITY)
  }
}
