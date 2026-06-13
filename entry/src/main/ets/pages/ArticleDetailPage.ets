import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { Article } from '../model/Article'
import { Comment } from '../model/Common'
import { HttpHelper } from '../utils/HttpHelper'
import { PreferencesHelper } from '../utils/PreferencesHelper'
import { RdbHelper } from '../utils/RdbHelper'
import { BackButton } from '../components/GlassPanel'
import { ImageUtil } from '../utils/ImageUtil'

@Entry
@Component
struct ArticleDetailPage {
  @State article: Article | null = null
  @State scrollOffset: number = 0
  @State isLoading: boolean = true
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  @State comments: Comment[] = []
  @State commentCount: number = 0
  @State commentText: string = ''
  @State showCommentInput: boolean = false
  @State isFavorite: boolean = false
  @State showToc: boolean = false
  @State tocItems: string[] = []
  @State fontSize: number = 15
  @State processedContent: string = ''
  private articleId: number = 0
  private httpHelper: HttpHelper = HttpHelper.getInstance()
  private prefHelper: PreferencesHelper = PreferencesHelper.getInstance()
  private rdbHelper: RdbHelper = RdbHelper.getInstance()
  private scroller: Scroller = new Scroller()

  // 预处理内容：将数据库中的字面量 \n 转换为真正的换行符
  private preprocessContent(raw: string): string {
    if (!raw) return ''
    // 数据库中存储的是字面量 \n（反斜杠+n），需要转为真正的换行符
    let result = raw.replace(/\\n/g, '\n')
    // 清理多余空行
    result = result.replace(/\n{3,}/g, '\n\n').trim()
    return result
  }

  async aboutToAppear() {
    const params = router.getParams() as Record<string, number>
    if (params) {
      this.articleId = params.articleId as number
    }
    this.article = await this.httpHelper.getArticleDetail(this.articleId)

    if (this.article && this.article.content) {
      // 预处理内容：转换换行符
      this.processedContent = this.preprocessContent(this.article.content)
      // 提取目录
      const titles: string[] = []
      const parts = this.processedContent.split('\n\n')
      for (const part of parts) {
        if (part.startsWith('【') && part.endsWith('】')) {
          titles.push(part)
        }
      }
      this.tocItems = titles
    }
    const isLoggedIn = await this.prefHelper.isLoggedIn()
    if (isLoggedIn && this.article) {
      const userId = await this.prefHelper.getUserId()
      this.isFavorite = await this.rdbHelper.isFavorite(userId, 'article', this.articleId)
      this.comments = await this.rdbHelper.getComments('article', this.articleId)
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
    if (this.isFavorite) {
      await this.rdbHelper.removeFavorite(userId, 'article', this.articleId)
      this.isFavorite = false
      promptAction.showToast({ message: '已取消收藏' })
    } else {
      const article = this.article!
      await this.rdbHelper.addFavorite(userId, 'article', this.articleId, article.title, article.coverImage)
      this.isFavorite = true
      promptAction.showToast({ message: '收藏成功' })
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
    const success = await this.rdbHelper.addComment(userId, 'article', this.articleId, this.commentText.trim(), nickName)
    if (success) {
      promptAction.showToast({ message: '评论成功' })
      this.commentText = ''
      this.showCommentInput = false
      this.comments = await this.rdbHelper.getComments('article', this.articleId)
      this.commentCount = this.comments.length
    }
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

  @Builder
  ContentBuilder(content: string) {
    Column({ space: 0 }) {
      ForEach(content.split('\n\n'), (paragraph: string) => {
        if (!paragraph || paragraph.trim().length === 0) {
          Column().height(AppSizes.SPACING_SM)
        } else if (paragraph.startsWith('[IMG:') && paragraph.endsWith(']')) {
          Image(ImageUtil.resolve(paragraph.substring(5, paragraph.length - 1)))
            .width('100%')
            .objectFit(ImageFit.Contain)
            .borderRadius(AppSizes.RADIUS_LG)
            .margin({ top: AppSizes.SPACING_LG, bottom: AppSizes.SPACING_MD })
            .alt($r('app.media.foreground'))
            .onClick(() => {
              router.pushUrl({
                url: 'pages/ImagePreviewPage',
                params: { images: JSON.stringify([paragraph.substring(5, paragraph.length - 1)]), index: 0 }
              })
            })
        } else if (paragraph.startsWith('【') && paragraph.endsWith('】')) {
          // 大标题段落
          Row() {
            Column()
              .width(3)
              .height(20)
              .backgroundColor(AppColors.PRIMARY)
              .borderRadius(2)
            Text(paragraph)
              .fontSize(this.fontSize + 3)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
              .margin({ left: AppSizes.SPACING_MD })
          }
          .width('100%')
          .margin({ top: AppSizes.SPACING_XL, bottom: AppSizes.SPACING_MD })
          .alignItems(VerticalAlign.Center)
        } else if (paragraph.startsWith('·') || paragraph.includes('\n·')) {
          // 列表段落
          Column({ space: AppSizes.SPACING_XS }) {
            ForEach(paragraph.split('\n'), (line: string) => {
              if (line.startsWith('·')) {
                Row() {
                  Text('●')
                    .fontSize(6)
                    .fontColor(AppColors.PRIMARY)
                    .margin({ right: AppSizes.SPACING_SM, top: 2 })
                  Text(line.substring(1).trim())
                    .fontSize(this.fontSize)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                    .lineHeight(26)
                    .layoutWeight(1)
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)
                .padding({ left: AppSizes.SPACING_SM })
              } else if (line.length > 0 && !line.startsWith('[')) {
                Text(line)
                  .fontSize(this.fontSize)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                  .lineHeight(26)
                  .width('100%')
                  .padding({ left: AppSizes.SPACING_SM + 14 })
              }
            })
          }
          .width('100%')
          .margin({ top: AppSizes.SPACING_XS })
        } else if (paragraph.match(/^\d+\./)) {
          // 数字列表段落
          Column({ space: AppSizes.SPACING_XS }) {
            ForEach(paragraph.split('\n'), (line: string) => {
              Row() {
                Text(line)
                  .fontSize(this.fontSize)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                  .lineHeight(26)
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: AppSizes.SPACING_SM })
            })
          }
          .width('100%')
          .margin({ top: AppSizes.SPACING_XS })
        } else if (paragraph.length > 0 && !paragraph.startsWith('[')) {
          // 普通段落
          Text(paragraph)
            .fontSize(this.fontSize)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
            .lineHeight(28)
            .width('100%')
            .letterSpacing(0.5)
            .margin({ top: AppSizes.SPACING_SM })
        }
      })
    }
    .width('100%')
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
        } else if (this.article) {
          Scroll(this.scroller) {
            Column() {
              // 封面图区域
              Stack() {
                Image(ImageUtil.resolve(this.article.coverImage))
                  .width('100%')
                  .height(260)
                  .objectFit(ImageFit.Cover)
                  .alt($r('app.media.foreground'))
                Column()
                  .width('100%')
                  .height(260)
                  .linearGradient({
                    direction: GradientDirection.Bottom,
                    colors: [['#00000000', 0.3], ['#00000099', 1]]
                  })
                Column() {
                  Text(this.article.title)
                    .fontSize(22)
                    .fontColor(AppColors.TEXT_WHITE)
                    .fontWeight(FontWeight.Bold)
                    .textShadow({ radius: 8, color: '#000000AA', offsetX: 0, offsetY: 2 })
                  Row() {
                    Text(this.article.category)
                      .fontSize(11)
                      .fontColor(AppColors.PRIMARY)
                      .backgroundColor('#FFFFFF')
                      .borderRadius(10)
                      .padding({ left: 10, right: 10, top: 3, bottom: 3 })
                    Text(`${this.article.readCount} 阅读`)
                      .fontSize(11)
                      .fontColor('#FFFFFFDD')
                      .margin({ left: AppSizes.SPACING_SM })
                  }
                  .margin({ top: AppSizes.SPACING_SM })
                }
                .width('100%')
                .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, bottom: AppSizes.SPACING_LG })
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .height(260)
              .alignContent(Alignment.BottomStart)

              // 文章信息栏
              Row() {
                Row() {
                  SymbolGlyph($r('sys.symbol.person'))
                    .fontSize(13)
                    .fontColor([AppColors.PRIMARY])
                  Text(this.article.author)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    .margin({ left: 4 })
                }
                Text('·')
                  .fontSize(16)
                  .fontColor(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
                  .margin({ left: AppSizes.SPACING_MD })
                Row() {
                  SymbolGlyph($r('sys.symbol.calendar'))
                    .fontSize(13)
                    .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                  Text(this.article.publishDate)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    .margin({ left: 4 })
                }
                .margin({ left: AppSizes.SPACING_MD })
                Blank()
                // 字体调节
                Row({ space: 6 }) {
                  Text('A-')
                    .fontSize(11)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    .onClick(() => { if (this.fontSize > 12) this.fontSize -= 1 })
                  Text('A+')
                    .fontSize(15)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    .onClick(() => { if (this.fontSize < 22) this.fontSize += 1 })
                }
              }
              .width('100%')
              .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD, bottom: AppSizes.SPACING_MD })

              Divider()
                .color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
                .strokeWidth(0.5)
                .margin({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG })

              // 摘要卡片
              Row() {
                Column()
                  .width(3)
                  .height(40)
                  .backgroundColor(AppColors.PRIMARY)
                  .borderRadius(2)
                Text(this.article.summary)
                  .fontSize(AppSizes.FONT_SM)
                  .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                  .lineHeight(22)
                  .margin({ left: AppSizes.SPACING_MD })
                  .layoutWeight(1)
              }
              .width('100%')
              .height('auto')
              .padding(AppSizes.SPACING_MD)
              .margin({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD })
              .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : '#F5F7FA')
              .borderRadius(AppSizes.RADIUS_MD)
              .alignItems(VerticalAlign.Top)

              // 正文区域
              Column() {
                this.ContentBuilder(this.processedContent)
              }
              .width('100%')
              .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_LG })

              Divider()
                .color(this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER)
                .strokeWidth(0.5)
                .margin({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG })

              // 评论区
              Column() {
                Row() {
                  Text('评论')
                    .fontSize(AppSizes.FONT_LG)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Bold)
                  Text(`(${this.commentCount})`)
                    .fontSize(AppSizes.FONT_LG)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                    .margin({ left: 4 })
                  Blank()
                  Button('写评论')
                    .height(30)
                    .fontSize(AppSizes.FONT_SM)
                    .fontColor(AppColors.PRIMARY)
                    .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                    .borderRadius(15)
                    .onClick(() => { this.showCommentInput = !this.showCommentInput })
                }
                .width('100%')

                if (this.showCommentInput) {
                  Row() {
                    TextInput({ placeholder: '写下你的评价...', text: this.commentText })
                      .layoutWeight(1)
                      .height(40)
                      .fontSize(AppSizes.FONT_SM)
                      .borderRadius(20)
                      .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
                      .placeholderColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .onChange((value: string) => { this.commentText = value })
                    Button('发送')
                      .height(40)
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(AppColors.TEXT_WHITE)
                      .backgroundColor(AppColors.PRIMARY)
                      .borderRadius(20)
                      .margin({ left: AppSizes.SPACING_SM })
                      .onClick(() => this.submitComment())
                  }
                  .width('100%')
                  .margin({ top: AppSizes.SPACING_MD })
                }

                if (this.comments.length === 0) {
                  Column() {
                    SymbolGlyph($r('sys.symbol.ellipsis_bubble'))
                      .fontSize(28)
                      .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                    Text('暂无评论，快来抢沙发吧~')
                      .fontSize(AppSizes.FONT_SM)
                      .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                      .margin({ top: AppSizes.SPACING_SM })
                  }
                  .width('100%')
                  .padding({ top: AppSizes.SPACING_XXL, bottom: AppSizes.SPACING_XXL })
                  .alignItems(HorizontalAlign.Center)
                } else {
                  Column({ space: AppSizes.SPACING_MD }) {
                    ForEach(this.comments, (comment: Comment) => {
                      Row() {
                        Stack() {
                          Column()
                            .width(34)
                            .height(34)
                            .borderRadius(AppSizes.RADIUS_FULL)
                            .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
                          Text(comment.nickName.charAt(0))
                            .fontSize(AppSizes.FONT_MD)
                            .fontColor(AppColors.PRIMARY)
                            .fontWeight(FontWeight.Bold)
                        }
                        Column() {
                          Row() {
                            Text(comment.nickName)
                              .fontSize(AppSizes.FONT_SM)
                              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                              .fontWeight(FontWeight.Medium)
                            Text(this.formatCommentTime(comment.createTime))
                              .fontSize(AppSizes.FONT_XS)
                              .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
                              .margin({ left: AppSizes.SPACING_SM })
                          }
                          Text(comment.content)
                            .fontSize(AppSizes.FONT_SM)
                            .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
                            .margin({ top: 2 })
                            .lineHeight(20)
                        }
                        .layoutWeight(1)
                        .margin({ left: AppSizes.SPACING_SM })
                        .alignItems(HorizontalAlign.Start)
                      }
                      .width('100%')
                    })
                  }
                  .width('100%')
                  .margin({ top: AppSizes.SPACING_MD })
                }
              }
              .width('100%')
              .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_MD, bottom: AppSizes.SPACING_LG })

              Column()
                .height(90)
            }
          }
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
          .edgeEffect(EdgeEffect.Spring)
          .onScroll(() => {
            this.scrollOffset = this.scroller.currentOffset().yOffset
          })
        }

        // 底部操作栏
        Row() {
          // 收藏按钮
          Row() {
            SymbolGlyph(this.isFavorite ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'))
              .fontSize(20)
              .fontColor([this.isFavorite ? '#FF4444' : (this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)])
          }
          .width(48)
          .height(42)
          .justifyContent(FlexAlign.Center)
          .borderRadius(AppSizes.RADIUS_MD)
          .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
          .onClick(() => this.toggleFavorite())

          Button('写评论')
            .layoutWeight(1)
            .height(42)
            .fontSize(AppSizes.FONT_SM)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
            .borderRadius(AppSizes.RADIUS_MD)
            .margin({ left: AppSizes.SPACING_SM })
            .onClick(() => { this.showCommentInput = !this.showCommentInput })
          Button('分享')
            .width(72)
            .height(42)
            .fontSize(AppSizes.FONT_SM)
            .fontColor(AppColors.TEXT_WHITE)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppSizes.RADIUS_MD)
            .margin({ left: AppSizes.SPACING_SM })
            .onClick(() => { promptAction.showToast({ message: '分享功能开发中' }) })
        }
        .width('100%')
        .padding({ left: AppSizes.SPACING_LG, right: AppSizes.SPACING_LG, top: AppSizes.SPACING_SM, bottom: AppSizes.SPACING_SM + 4 })
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
        .backgroundBlurStyle(BlurStyle.Thin)
        .shadow({ radius: 12, color: '#0A1A2E10', offsetX: 0, offsetY: -2 })
      }
      .width('100%')
      .height('100%')

      // 返回按钮
      BackButton({ lightMode: this.scrollOffset < 50 })
        .position({ x: AppSizes.SPACING_MD, y: AppSizes.SAFE_AREA_TOP + AppSizes.SPACING_SM })

      // 目录按钮
      Row() {
        SymbolGlyph($r('sys.symbol.list_bullet'))
          .fontSize(16)
          .fontColor([AppColors.TEXT_WHITE])
      }
      .width(34)
      .height(34)
      .borderRadius(AppSizes.RADIUS_FULL)
      .backgroundColor('#77000000')
      .justifyContent(FlexAlign.Center)
      .position({ x: '84%', y: AppSizes.SAFE_AREA_TOP + AppSizes.SPACING_SM })
      .onClick(() => { this.showToc = !this.showToc })

      // 目录浮层
      if (this.showToc) {
        Column() {
          Row() {
            Text('目录导航')
              .fontSize(AppSizes.FONT_LG)
              .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)
            Blank()
            Row() {
              Text('关闭')
                .fontSize(AppSizes.FONT_SM)
                .fontColor(AppColors.PRIMARY)
            }
            .padding({ left: AppSizes.SPACING_SM, right: AppSizes.SPACING_SM, top: 4, bottom: 4 })
            .backgroundColor(AppColors.PRIMARY_LIGHT)
            .borderRadius(AppSizes.RADIUS_SM)
            .onClick(() => { this.showToc = false })
          }
          .width('100%')
          .margin({ bottom: AppSizes.SPACING_MD })

          List({ space: 2 }) {
            ForEach(this.tocItems, (title: string) => {
              ListItem() {
                Row() {
                  Text(title.replace(/【|】/g, ''))
                    .fontSize(AppSizes.FONT_MD)
                    .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                    .layoutWeight(1)
                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(12)
                    .fontColor([this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT])
                }
                .width('100%')
                .padding({ top: 12, bottom: 12, left: AppSizes.SPACING_SM, right: AppSizes.SPACING_SM })
              }
              .borderRadius(AppSizes.RADIUS_SM)
              .onClick(() => { this.showToc = false })
            })
          }
          .width('100%')
          .layoutWeight(1)
          .divider({ strokeWidth: 0.5, color: this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER, startMargin: 16, endMargin: 16 })
        }
        .width('72%')
        .height('55%')
        .padding(AppSizes.SPACING_LG)
        .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
        .borderRadius(AppSizes.RADIUS_LG)
        .shadow({ radius: 24, color: '#22000000', offsetX: 0, offsetY: 6 })
        .position({ x: '14%', y: '22%' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isDarkMode ? DarkColors.BACKGROUND : AppColors.BACKGROUND)
    .transition(TransitionEffect.OPACITY)
  }
}
