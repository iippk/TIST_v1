export class ImageUtil {
  static readonly LOCAL_PREFIX: string = 'local:'

  static resolve(src: string): Resource | string {
    if (!src) return $r('app.media.foreground')
    if (src.startsWith(ImageUtil.LOCAL_PREFIX)) {
      const name = src.substring(ImageUtil.LOCAL_PREFIX.length)
      return $r('app.media.' + name)
    }
    return src
  }

  static resolveArray(srcArray: string[]): (Resource | string)[] {
    if (!srcArray || srcArray.length === 0) return [$r('app.media.foreground')]
    return srcArray.map((item: string) => ImageUtil.resolve(item))
  }

  static isLocal(src: string): boolean {
    if (!src) return false
    return src.startsWith(ImageUtil.LOCAL_PREFIX)
  }
}
