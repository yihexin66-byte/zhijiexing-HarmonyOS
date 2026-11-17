import { Typography } from '../theme/Typography'

/**
 * 设置行（实训 8-3 协作卡 D）
 * 变体轴「类型：跳转/下拉值」：value 非空即下拉值态（右侧值 + ic_down），
 * 为空即跳转态（右侧 ic_right）。fontOffset 供全局字号调节透传。
 * 行内细节未逐项精读，按令牌惯例（高约 56、16 左右 padding），已记入「拿不准」。
 * 实训 8-5 卡C 新增 selected（默认 false，原有调用方零影响）：
 * 分栏时标记右栏正在显示的那一行——选中态 brand_primary_soft 底，图标/标题/箭头改主色。
 */
@ComponentV2
export struct SettingRow {
  @Param icon: ResourceStr = ''
  @Param title: string = ''
  @Param value: string = ''
  @Param fontOffset: number = 0
  @Param selected: boolean = false
  @Event onTap: () => void = () => {}

  build() {
    Row({ space: 12 }) {
      Image(this.icon)
        .width(20)
        .height(20)
        .fillColor(this.selected ? $r('app.color.brand_primary') : $r('app.color.text_secondary'))
      Text(this.title)
        .fontSize(Typography.scaled(Typography.BODY_STEM, this.fontOffset))
        .fontColor(this.selected ? $r('app.color.brand_primary') : $r('app.color.text_primary'))
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      if (this.value.length > 0) {
        Text(this.value)
          .fontSize(Typography.scaled(Typography.BODY_SMALL, this.fontOffset))
          .fontColor($r('app.color.text_secondary'))
        Image($r('app.media.ic_down'))
          .width(14)
          .height(14)
          .fillColor(this.selected ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
      } else {
        Image($r('app.media.ic_right'))
          .width(14)
          .height(14)
          .fillColor(this.selected ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(this.selected ? $r('app.color.brand_primary_soft') : $r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_md'))
    .onClick(() => {
      this.onTap()
    })
  }
}
