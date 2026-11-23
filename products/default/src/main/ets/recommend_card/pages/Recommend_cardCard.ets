@Entry
@ComponentV2
struct Recommend_cardCard {
  @Local badge: string = ''
  @Local title: string = ''
  @Local detail: string = '正在准备卡片数据'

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

      Button('刷新示例')
        .width('100%')
        .backgroundColor($r('app.color.brand_primary'))
        .fontColor($r('app.color.text_on_primary'))
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: {
              actionName: 'refreshDemo'
            }
          })
        })
    }
    .height('100%')
    .padding(12)
    .backgroundColor($r('app.color.bg_card'))
  }
}
