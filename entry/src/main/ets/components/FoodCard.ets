import { AppColors, AppSizes, DarkColors } from '../common/Theme'
import { Food } from '../model/Food'

@Component
export struct FoodCard {
  @Prop food: Food
  @StorageLink('isDarkMode') isDarkMode: boolean = false
  onCardClick?: () => void

  build() {
    Row() {
      Image(this.food.images[0])
        .width(100).height(100)
        .objectFit(ImageFit.Cover)
        .borderRadius(AppSizes.RADIUS_MD)
        .alt($r('app.media.foreground'))

      Column() {
        Text(this.food.name)
          .fontSize(AppSizes.FONT_LG)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.food.category)
          .fontSize(AppSizes.FONT_SM)
          .fontColor(AppColors.PRIMARY)
          .margin({ top: AppSizes.SPACING_XXS })
        Text(this.food.description)
          .fontSize(AppSizes.FONT_SM)
          .fontColor(this.isDarkMode ? DarkColors.TEXT_SECONDARY : AppColors.TEXT_SECONDARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: AppSizes.SPACING_XXS })
        Row() {
          Row() {
            ForEach([1, 2, 3, 4, 5], (item: number) => {
              Text('★').fontSize(AppSizes.FONT_XS)
                .fontColor(item <= Math.round(this.food.rating) ? AppColors.PRIMARY : AppColors.DIVIDER)
            })
          }
          Text(this.food.avgPrice)
            .fontSize(AppSizes.FONT_SM)
            .fontColor(AppColors.PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ left: AppSizes.SPACING_SM })
        }.margin({ top: AppSizes.SPACING_XS })
      }.layoutWeight(1).margin({ left: AppSizes.SPACING_MD }).alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(AppSizes.SPACING_SM)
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
