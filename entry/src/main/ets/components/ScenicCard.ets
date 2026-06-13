import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { ScenicSpot } from '../model/ScenicSpot'

@Component
export struct ScenicCard {
  @Prop scenic: ScenicSpot
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onCardClick?: () => void

  build() {
    Column() {
      Stack() {
        Image(this.scenic.images[0])
          .width('100%')
          .height(AppSizes.CARD_IMAGE_HEIGHT)
          .objectFit(ImageFit.Cover)
          .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
          .alt($r('app.media.foreground'))
        Column()
          .width('100%')
          .height(AppSizes.CARD_IMAGE_HEIGHT)
          .borderRadius({ topLeft: AppSizes.RADIUS_MD, topRight: AppSizes.RADIUS_MD })
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [['#00000000', 0.5], ['#00000033', 1]]
          })
        if (this.scenic.isHot) {
          Text('HOT')
            .fontSize(AppSizes.FONT_XS)
            .fontColor(AppColors.TEXT_WHITE)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius({ topLeft: AppSizes.RADIUS_MD, bottomRight: AppSizes.RADIUS_MD })
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        }
      }
      .width('100%')
      .height(AppSizes.CARD_IMAGE_HEIGHT)
      .alignContent(Alignment.TopStart)

      Column() {
        Text(this.scenic.name)
          .fontSize(AppSizes.FONT_LG)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          Text('★').fontSize(AppSizes.FONT_XS).fontColor(AppColors.PRIMARY)
          Text(this.scenic.rating.toFixed(1)).fontSize(AppSizes.FONT_XS).fontColor(AppColors.PRIMARY).margin({ left: 2 })
          Text(this.scenic.category).fontSize(AppSizes.FONT_XS).fontColor(AppColors.PRIMARY)
            .margin({ left: AppSizes.SPACING_SM })
        }.margin({ top: AppSizes.SPACING_XXS })
      }
      .padding(AppSizes.SPACING_SM)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(this.isDarkMode ? DarkColors.CARD_BG : AppColors.CARD_BG)
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(AppSizes.RADIUS_MD)
    .border({ width: 0.5, color: this.isDarkMode ? DarkColors.DIVIDER : AppColors.DIVIDER })
    .shadow({ radius: 8, color: this.isDarkMode ? DarkColors.SHADOW : AppColors.SHADOW, offsetX: 0, offsetY: 4 })
    .onClick(() => {
      if (this.onCardClick) {
        this.onCardClick()
      }
    })
  }
}
