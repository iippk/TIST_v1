import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { Article } from '../model/Article'

@Component
export struct ArticleCard {
  @Prop article: Article
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onCardClick?: () => void

  build() {
    Column() {
      Stack() {
        Image(this.article.coverImage)
          .width('100%')
          .height(120)
          .objectFit(ImageFit.Cover)
          .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
          .alt($r('app.media.foreground'))
        Column()
          .width('100%')
          .height(120)
          .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
          .linearGradient({ direction: GradientDirection.Bottom, colors: [['#00000000', 0.5], ['#00000044', 1]] })
      }
      .width('100%')
      .height(120)

      Column() {
        Text(this.article.title)
          .fontSize(AppSizes.FONT_MD)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          Text(this.article.category)
            .fontSize(AppSizes.FONT_XS)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor(this.isDarkMode ? DarkColors.PRIMARY_LIGHT : AppColors.PRIMARY_LIGHT)
            .borderRadius(AppSizes.RADIUS_XS)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          Text(this.article.author)
            .fontSize(AppSizes.FONT_XS)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
            .margin({ left: AppSizes.SPACING_SM })
          Text(`${this.article.readCount}阅读`)
            .fontSize(AppSizes.FONT_XS)
            .fontColor(this.isDarkMode ? DarkColors.TEXT_HINT : AppColors.TEXT_HINT)
            .margin({ left: AppSizes.SPACING_SM })
        }.margin({ top: AppSizes.SPACING_XS })
      }
      .padding(AppSizes.SPACING_SM)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(AppSizes.RADIUS_MD)
    .border({ width: 0.5, color: this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER })
    .shadow({ radius: 8, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 2 })
    .onClick(() => {
      if (this.onCardClick) {
        this.onCardClick()
      }
    })
  }
}
