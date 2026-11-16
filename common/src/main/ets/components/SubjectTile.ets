import { Typography } from '../theme/Typography'

/**
 * 科目卡（实训 8-3 协作卡 C）
 * 验收要点：图标居左（不是居中）。图标块 + 科目名 + 试卷数。
 */
@ComponentV2
export struct SubjectTile {
  @Param name: string = ''
  @Param paperCount: number = 0
  @Param icon: ResourceStr = ''
  @Event onTap: () => void = () => {}

  build() {
    Row({ space: 12 }) {
      // 图标块：48×48 圆角软底，居左
      Row() {
        Image(this.icon)
          .width(28)
          .height(28)
          .objectFit(ImageFit.Contain)
      }
      .width(48)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .borderRadius($r('app.float.radius_md'))
      .backgroundColor($r('app.color.brand_primary_soft'))

      Column({ space: 4 }) {
        Text(this.name)
          .fontSize(Typography.BODY_STEM)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${this.paperCount} 张试卷`)
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.text_tertiary'))
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Image($r('app.media.ic_right'))
        .width(16)
        .height(16)
        .fillColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_md'))
    .onClick(() => {
      this.onTap()
    })
  }
}
