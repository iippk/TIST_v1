import { router } from '@kit.ArkUI'
import { AppColors, AppSizes } from '../common/Theme'
import { BackButton } from '../components/GlassPanel'
import { ImageUtil } from '../utils/ImageUtil'

@Entry
@Component
struct ImagePreviewPage {
  @State images: string[] = []
  @State currentIndex: number = 0
  @State imgScale: number = 1

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    if (params) {
      if (params.images) {
        // images 可能是 JSON 字符串或已解析的数组
        if (typeof params.images === 'string') {
          this.images = JSON.parse(params.images as string) as string[]
        } else {
          this.images = params.images as string[]
        }
      }
      if (params.index !== undefined) {
        this.currentIndex = params.index as number
      }
    }
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#000000E6')

      Swiper() {
        ForEach(this.images, (img: string) => {
          Stack() {
            Image(ImageUtil.resolve(img))
              .width('100%')
              .objectFit(ImageFit.Contain)
              .scale({ x: this.imgScale, y: this.imgScale })
              .gesture(
                PinchGesture()
                  .onActionUpdate((event: GestureEvent) => {
                    this.imgScale = event.scale
                  })
                  .onActionEnd(() => {
                    if (this.imgScale < 0.8) {
                      animateTo({ duration: 200 }, () => { this.imgScale = 1 })
                    } else if (this.imgScale > 3) {
                      animateTo({ duration: 200 }, () => { this.imgScale = 3 })
                    }
                  })
              )
          }
          .width('100%')
          .height('100%')
        })
      }
      .width('100%')
      .layoutWeight(1)
      .index(this.currentIndex)
      .indicator(this.images.length > 1)
      .onChange((index: number) => {
        this.currentIndex = index
        this.imgScale = 1
      })

      Row() {
        BackButton({ lightMode: true })
        Column().layoutWeight(1)
        Text(`${this.currentIndex + 1} / ${this.images.length}`)
          .fontSize(AppSizes.FONT_MD)
          .fontColor(AppColors.TEXT_WHITE)
          .backgroundColor('#00000066')
          .borderRadius(AppSizes.RADIUS_FULL)
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 60 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
