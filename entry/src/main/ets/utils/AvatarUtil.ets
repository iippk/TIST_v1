import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { fileIo as fs } from '@kit.CoreFileKit'
import { common } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'

/**
 * 头像工具类
 * 严格按照华为开发者文档规范实现
 *
 * 核心流程（华为官方推荐）：
 * 1. PhotoViewPicker 选择图片 → 获取临时授权URI
 * 2. fs.openSync 打开URI获取源文件fd
 * 3. fs.openSync 打开沙箱路径获取目标文件fd
 * 4. fs.copyFileSync(srcFd, destFd) 通过fd同步复制
 * 5. fs.closeSync 关闭文件描述符释放资源
 */
export class AvatarUtil {
  private static instance: AvatarUtil | null = null
  private static readonly AVATAR_DIR: string = 'avatars'

  static getInstance(): AvatarUtil {
    if (!AvatarUtil.instance) {
      AvatarUtil.instance = new AvatarUtil()
    }
    return AvatarUtil.instance
  }

  /**
   * 打开系统相册选择头像
   */
  async pickAvatar(context: common.UIAbilityContext): Promise<string> {
    // 1. 拉起系统图库选择器
    let result: photoAccessHelper.PhotoSelectResult
    try {
      const config: photoAccessHelper.PhotoSelectOptions = {
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      }
      const picker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker()
      result = await picker.select(config)
    } catch (e) {
      console.error('[AvatarUtil] 打开相册失败:', JSON.stringify(e))
      promptAction.showToast({ message: '打开相册失败' })
      return ''
    }

    if (!result.photoUris || result.photoUris.length === 0) {
      return '' // 用户取消了选择
    }

    const sourceUri: string = result.photoUris[0]
    console.info('[AvatarUtil] 选择的图片URI: ' + sourceUri)

    // 2. 复制到沙箱
    const savedPath: string = this.copyToSandbox(context, sourceUri)
    if (savedPath) {
      console.info('[AvatarUtil] 头像保存到: ' + savedPath)
    }
    return savedPath
  }

  /**
   * 将选中的图片复制到应用沙箱目录
   */
  private copyToSandbox(context: common.UIAbilityContext, sourceUri: string): string {
    const dir: string = context.filesDir + '/' + AvatarUtil.AVATAR_DIR

    // 确保目录存在
    try {
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir)
      }
    } catch (_) {
      try { fs.mkdirSync(dir) } catch (_2) {}
    }

    // 清理旧头像
    try {
      const files = fs.listFileSync(dir)
      for (const file of files) {
        if (file.startsWith('avatar_')) {
          try { fs.unlinkSync(dir + '/' + file) } catch (_) {}
        }
      }
    } catch (_) {}

    // 时间戳文件名
    const fileName: string = 'avatar_' + Date.now() + '.jpg'
    const destPath: string = dir + '/' + fileName

    // 方式1：直接用URI和路径复制（最简单，API 12+支持）
    try {
      fs.copyFileSync(sourceUri, destPath)
      const stat = fs.statSync(destPath)
      if (stat.size > 0) {
        console.info('[AvatarUtil] 方式1成功: ' + destPath + ' size=' + stat.size)
        return destPath
      }
    } catch (e) {
      console.warn('[AvatarUtil] 方式1(copyFileSync URI)失败:', JSON.stringify(e))
    }

    // 方式2：通过fd复制（华为官方推荐）
    let srcFd: number = -1
    let destFd: number = -1
    try {
      srcFd = fs.openSync(sourceUri, fs.OpenMode.READ_ONLY).fd
      destFd = fs.openSync(destPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE).fd
      fs.copyFileSync(srcFd, destFd)

      const stat = fs.statSync(destPath)
      if (stat.size > 0) {
        console.info('[AvatarUtil] 方式2成功: ' + destPath + ' size=' + stat.size)
        return destPath
      }
    } catch (e) {
      console.warn('[AvatarUtil] 方式2(copyFileSync fd)失败:', JSON.stringify(e))
    } finally {
      try { if (srcFd >= 0) fs.closeSync(srcFd) } catch (_) {}
      try { if (destFd >= 0) fs.closeSync(destFd) } catch (_) {}
    }

    // 方式3：流式读写（最底层兜底）
    srcFd = -1
    destFd = -1
    try {
      srcFd = fs.openSync(sourceUri, fs.OpenMode.READ_ONLY).fd
      destFd = fs.openSync(destPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE).fd
      const bufSize = 8192
      const buf = new ArrayBuffer(bufSize)
      let readLen = fs.readSync(srcFd, buf)
      while (readLen > 0) {
        const writeBuf = new ArrayBuffer(readLen)
        const srcView = new Uint8Array(buf)
        const dstView = new Uint8Array(writeBuf)
        for (let i = 0; i < readLen; i++) {
          dstView[i] = srcView[i]
        }
        fs.writeSync(destFd, writeBuf)
        readLen = fs.readSync(srcFd, buf)
      }
      fs.closeSync(srcFd)
      fs.closeSync(destFd)
      srcFd = -1
      destFd = -1

      const stat = fs.statSync(destPath)
      if (stat.size > 0) {
        console.info('[AvatarUtil] 方式3成功: ' + destPath + ' size=' + stat.size)
        return destPath
      }
    } catch (e) {
      console.error('[AvatarUtil] 方式3(流式)也失败:', JSON.stringify(e))
    } finally {
      try { if (srcFd >= 0) fs.closeSync(srcFd) } catch (_) {}
      try { if (destFd >= 0) fs.closeSync(destFd) } catch (_) {}
    }

    promptAction.showToast({ message: '图片保存失败，请重试' })
    return ''
  }
}
