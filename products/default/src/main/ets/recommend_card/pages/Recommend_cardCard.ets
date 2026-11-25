@Entry
@ComponentV2
struct Recommend_cardCard {
  @Local badge: string = '加载中'
  @Local title: string = '智题通 · 推荐试卷'
  @Local detail: string = '正在加载推荐试卷'

  build() {
    Column({ space: 8 }) {
      Text(this.badge)
        .fontSize(10)
        .fontColor($r('app.color.brand_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(this.title)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(this.detail)
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
        .alignSelf(ItemAlign.Stretch)

      Button('换一套')
        .width('100%')
        .backgroundColor($r('app.color.brand_primary'))
        .fontColor($r('app.color.text_on_primary'))
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: {
              actionName: 'refresh'
            }
          })
        })
    }
    .height('100%')
    .padding(12)
    .backgroundColor($r('app.color.bg_card'))
  }
}
