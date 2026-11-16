import { Typography } from '../theme/Typography'
import { ZtTag, TagTone } from './ZtTag'

/**
 * 考卷行（实训 8-3 协作卡 C）
 * levelText 非空时在标题前加等级小标签；bestScore=-1 即未考（右侧灰标签）。
 * 该集在画布右列未逐项精读，间距按令牌惯例，已记入「拿不准」。
 */
@ComponentV2
export struct PaperListRow {
  @Param title: string = ''
  @Param levelText: string = ''
  @Param questionCount: number = 0
  @Param durationMinutes: number = 0
  @Param passScore: number = 0
  @Param attemptText: string = ''
  @Param bestScore: number = -1
  @Event onTap: () => void = () => {}

  private meta(): string {
    const parts: string[] = [`${this.questionCount} 题`, `${this.durationMinutes} 分钟`, `及格 ${this.passScore}`]
    if (this.attemptText.length > 0) {
      parts.push(this.attemptText)
    }
    return parts.join(' · ')
  }

  build() {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Row({ space: 6 }) {
          if (this.levelText.length > 0) {
            ZtTag({ text: this.levelText, tone: TagTone.BLUE })
          }
          Text(this.title)
            .fontSize(Typography.BODY_STEM)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')
        Text(this.meta())
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.text_tertiary'))
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      if (this.bestScore >= 0) {
        Column({ space: 2 }) {
          Text(`${this.bestScore}`)
            .fontSize(Typography.NUMBER_MEDIUM)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.bestScore >= this.passScore
              ? $r('app.color.status_success') : $r('app.color.brand_primary'))
          Text('最好成绩')
            .fontSize(Typography.CAPTION)
            .fontColor($r('app.color.text_tertiary'))
        }
        .alignItems(HorizontalAlign.End)
      } else {
        ZtTag({ text: '未考', tone: TagTone.GRAY })
      }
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
