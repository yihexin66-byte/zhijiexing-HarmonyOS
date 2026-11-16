import { Typography } from '../theme/Typography'

/** 标签五种色调（对应 Figma「标签」集变体轴：色调 蓝/绿/橙/红/灰） */
export enum TagTone {
  BLUE = 0,
  GREEN = 1,
  ORANGE = 2,
  RED = 3,
  GRAY = 4
}

/**
 * 通用小标签（实训 8-3 协作卡 A）
 * 读稿：高 22 Hug、左右 padding 8、上下 3、圆角 8、文字 说明 12/16；
 * 浅底 + 同系主色字（灰档用 bg_secondary + text_secondary）。
 */
@ComponentV2
export struct ZtTag {
  @Param text: string = ''
  @Param tone: TagTone = TagTone.BLUE

  private bgColor(): ResourceColor {
    switch (this.tone) {
      case TagTone.BLUE: return $r('app.color.brand_primary_soft')
      case TagTone.GREEN: return $r('app.color.status_success_soft')
      case TagTone.ORANGE: return $r('app.color.status_warning_soft')
      case TagTone.RED: return $r('app.color.status_error_soft')
      default: return $r('app.color.bg_secondary')
    }
  }

  private fgColor(): ResourceColor {
    switch (this.tone) {
      case TagTone.BLUE: return $r('app.color.brand_primary')
      case TagTone.GREEN: return $r('app.color.status_success')
      case TagTone.ORANGE: return $r('app.color.status_warning')
      case TagTone.RED: return $r('app.color.status_error')
      default: return $r('app.color.text_secondary')
    }
  }

  build() {
    Text(this.text)
      .fontSize(Typography.CAPTION)
      .lineHeight(16)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.fgColor())
      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      .backgroundColor(this.bgColor())
      .borderRadius(8)
  }
}
