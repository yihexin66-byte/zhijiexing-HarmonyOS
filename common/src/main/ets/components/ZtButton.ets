import { Typography } from '../theme/Typography'

/** 按钮四种权重（对应 Figma「按钮」集变体轴：类型） */
export enum ButtonKind {
  PRIMARY = 0,   // 主要：brand_primary 底 + 白字
  SECONDARY = 1, // 次要：brand_primary_soft 底 + 主色字
  TEXT = 2,      // 文字：无底 + 主色字
  DANGER = 3     // 危险：status_error_soft 底 + 错误色字
}

/**
 * 通用按钮（实训 8-3 协作卡 A）
 * 读稿：高 44、圆角全圆、左右 padding 24、图标文字间距 8、文字 15/22 Medium；
 * 禁用态整体 40% 透明度；加载态转圈 + 「处理中…」且不响应点击。
 */
@ComponentV2
export struct ZtButton {
  @Param text: string = ''
  @Param kind: ButtonKind = ButtonKind.PRIMARY
  @Param disabled: boolean = false
  @Param loading: boolean = false
  @Param fontOffset: number = 0
  // 8-4 页面还原补充：设计稿退出登录/交卷等主操作为通栏按钮，默认仍按内容宽
  @Param fullWidth: boolean = false
  @Event onTap: () => void = () => {}

  private bgColor(): ResourceColor {
    switch (this.kind) {
      case ButtonKind.PRIMARY: return $r('app.color.brand_primary')
      case ButtonKind.SECONDARY: return $r('app.color.brand_primary_soft')
      case ButtonKind.DANGER: return $r('app.color.status_error_soft')
      default: return Color.Transparent
    }
  }

  private fgColor(): ResourceColor {
    switch (this.kind) {
      case ButtonKind.PRIMARY: return $r('app.color.text_on_primary')
      case ButtonKind.DANGER: return $r('app.color.status_error')
      default: return $r('app.color.brand_primary')
    }
  }

  build() {
    Row({ space: 8 }) {
      if (this.loading) {
        LoadingProgress()
          .width(18)
          .height(18)
          .color(this.fgColor())
        Text('处理中…')
          .fontSize(Typography.scaled(Typography.BODY, this.fontOffset))
          .lineHeight(Typography.scaled(Typography.BODY, this.fontOffset) * 22 / 15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.fgColor())
      } else {
        Text(this.text)
          .fontSize(Typography.scaled(Typography.BODY, this.fontOffset))
          .lineHeight(Typography.scaled(Typography.BODY, this.fontOffset) * 22 / 15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.fgColor())
      }
    }
    .height(44)
    .width(this.fullWidth ? '100%' : 'auto')
    .padding({ left: 24, right: 24 })
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.bgColor())
    .borderRadius(999)
    .opacity(this.disabled ? 0.4 : 1)
    .onClick(() => {
      // 禁用与加载中均不响应点击
      if (!this.disabled && !this.loading) {
        this.onTap()
      }
    })
  }
}
