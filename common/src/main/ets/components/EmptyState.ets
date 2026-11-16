import { Typography } from '../theme/Typography'
import { ZtButton, ButtonKind } from './ZtButton'

/** 空态种类（对应 Figma「空态」集变体轴：类型） */
export enum EmptyKind {
  NO_RECORD = 0,     // 无考试记录
  NO_CERT = 1,       // 暂无证书
  NO_WRONG = 2,      // 暂无错题
  LOAD_FAILED = 3,   // 加载失败（带重试）
  NO_PAPER = 4,      // 暂无试卷
  LOADING = 5        // 加载中（LoadingProgress，无插画）
}

/**
 * 空态占位（实训 8-3 协作卡 D）
 * message 为空时用设计稿默认文案；LOAD_FAILED 的重试复用 ZtButton 次要样式；
 * 插画素材 empty_records/empty_certificates/empty_no_wrong/empty_error/empty_no_paper。
 */
@ComponentV2
export struct EmptyState {
  @Param kind: EmptyKind = EmptyKind.NO_RECORD
  @Param message: string = ''
  @Event onRetry: () => void = () => {}

  private text(): string {
    if (this.message.length > 0) {
      return this.message
    }
    switch (this.kind) {
      case EmptyKind.NO_RECORD: return '暂无考试记录'
      case EmptyKind.NO_CERT: return '暂未获得证书'
      case EmptyKind.NO_WRONG: return '暂无错题，保持！'
      case EmptyKind.LOAD_FAILED: return '加载失败，请检查网络'
      case EmptyKind.NO_PAPER: return '暂无试卷'
      default: return '加载中…'
    }
  }

  private illustration(): ResourceStr {
    switch (this.kind) {
      case EmptyKind.NO_RECORD: return $r('app.media.empty_records')
      case EmptyKind.NO_CERT: return $r('app.media.empty_certificates')
      case EmptyKind.NO_WRONG: return $r('app.media.empty_no_wrong')
      case EmptyKind.LOAD_FAILED: return $r('app.media.empty_error')
      case EmptyKind.NO_PAPER: return $r('app.media.empty_no_paper')
      default: return ''
    }
  }

  build() {
    Column({ space: 16 }) {
      if (this.kind === EmptyKind.LOADING) {
        LoadingProgress()
          .width(48)
          .height(48)
          .color($r('app.color.brand_primary'))
      } else {
        Image(this.illustration())
          .width(120)
          .height(120)
          .objectFit(ImageFit.Contain)
      }
      Text(this.text())
        .fontSize(Typography.BODY_SMALL)
        .fontColor($r('app.color.text_tertiary'))
        .textAlign(TextAlign.Center)
      if (this.kind === EmptyKind.LOAD_FAILED) {
        ZtButton({ text: '重试', kind: ButtonKind.SECONDARY, onTap: () => {
          this.onRetry()
        } })
      }
    }
    .width('100%')
    .padding({ top: 32, bottom: 32 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
