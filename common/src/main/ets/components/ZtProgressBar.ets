/**
 * 线性进度条（实训 8-3 协作卡 A）
 * 参数表约定 value 为 0~1 的比例值；读稿未精读该集，
 * 轨道/进度色按令牌惯例（bg_secondary 轨道 + brand_primary 进度），已记入「拿不准」。
 */
@ComponentV2
export struct ZtProgressBar {
  @Param value: number = 0

  private ratio(): string {
    const v = Math.min(1, Math.max(0, this.value))
    return `${(v * 100).toFixed(1)}%`
  }

  build() {
    Row() {
      Row()
        .width(this.ratio())
        .height('100%')
        .backgroundColor($r('app.color.brand_primary'))
        .borderRadius(999)
    }
    .width('100%')
    .height(6)
    .backgroundColor($r('app.color.bg_secondary'))
    .borderRadius(999)
    .alignItems(VerticalAlign.Center)
  }
}
