import { Typography } from '../theme/Typography'

/**
 * 考试记录行（实训 8-3 协作卡 C）
 * 左：标题 + 「时间 · 提交方式」说明；右：得分（passed 绿 / 未过红）+「用时 …」。
 * 该集未逐项精读，间距按令牌惯例，已记入「拿不准」。
 */
@ComponentV2
export struct RecordRow {
  @Param title: string = ''
  @Param timeText: string = ''
  @Param submitTypeText: string = ''
  @Param score: number = 0
  @Param usedTimeText: string = ''
  @Param passed: boolean = false
  @Event onTap: () => void = () => {}

  private meta(): string {
    const parts: string[] = []
    if (this.timeText.length > 0) {
      parts.push(this.timeText)
    }
    if (this.submitTypeText.length > 0) {
      parts.push(this.submitTypeText)
    }
    return parts.join(' · ')
  }

  build() {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(Typography.BODY_STEM)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Text(this.meta())
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.text_tertiary'))
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 2 }) {
        Text(`${this.score}`)
          .fontSize(Typography.NUMBER_MEDIUM)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.passed
            ? $r('app.color.status_success') : $r('app.color.status_error'))
        Text(`用时 ${this.usedTimeText}`)
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.text_tertiary'))
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_md'))
    .onClick(() => {
      this.onTap()
    })
  }
}
