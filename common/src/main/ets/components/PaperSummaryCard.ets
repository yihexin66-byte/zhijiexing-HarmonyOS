import { Typography } from '../theme/Typography'
import { ZtTag, TagTone } from './ZtTag'

/**
 * 试卷汇总卡（实训 8-3 协作卡 C）
 * 读稿：328×76 Hug、gap 12、padding 16/14、bg_card、圆角按 radius_md；
 * 变体「已考/未考」：已考右侧分数（NUMBER_MEDIUM 主色）+「最好成绩」说明，
 * 未考右侧灰色小标签「未考」。bestScore=-1 即未考。
 */
@ComponentV2
export struct PaperSummaryCard {
  @Param title: string = ''
  @Param levelText: string = ''
  @Param metaText: string = ''
  @Param bestScore: number = -1
  @Event onTap: () => void = () => {}

  build() {
    Row({ space: 12 }) {
      if (this.levelText.length > 0) {
        ZtTag({ text: this.levelText, tone: TagTone.BLUE })
      }
      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(Typography.TITLE_2)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Text(this.metaText)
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
            .fontColor($r('app.color.brand_primary'))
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
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_md'))
    .onClick(() => {
      this.onTap()
    })
  }
}
