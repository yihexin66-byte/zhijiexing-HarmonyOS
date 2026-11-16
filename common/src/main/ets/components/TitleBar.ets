import { Typography } from '../theme/Typography'

/**
 * 标题栏（实训 8-3 协作卡 D）
 * 变体轴「类型」：showBack=true 返回态（左返回箭头 + 居中标题）；
 * false 即大标题态（左对齐大标题，无返回）。
 */
@ComponentV2
export struct TitleBar {
  @Param title: string = ''
  @Param showBack: boolean = true
  @Event onBack: () => void = () => {}

  build() {
    if (this.showBack) {
      Stack({ alignContent: Alignment.Start }) {
        Text(this.title)
          .fontSize(Typography.TITLE_2)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 4 }) {
          Image($r('app.media.ic_left'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.text_primary'))
        }
        .height('100%')
        .padding({ left: 16 })
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.onBack()
        })
      }
      .width('100%')
      .height(48)
    } else {
      // 大标题态：左对齐 DISPLAY
      Text(this.title)
        .fontSize(Typography.DISPLAY)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .textAlign(TextAlign.Start)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    }
  }
}
