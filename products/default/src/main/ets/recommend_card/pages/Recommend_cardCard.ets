@Entry
@ComponentV2
struct Recommend_cardCard {
  // 变量名与提供方发送的数据字段保持一致
  @Local title: string = '智题通 · 推荐试卷'
  @Local detail: string = '正在加载推荐试卷'
  @Local badge: string = '加载中'
  @Local paperId: string = ''

  build() {
    Column({ space: 6 }) {
      Text(this.badge)
        .fontSize(10)
        .fontColor($r('app.color.brand_primary'))
        .maxLines(1)

      // 右上角是背景插画，标题右侧留出空间
      Text(this.title)
        .width('100%')
        .padding({ right: 28 })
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

      // 底部一行：主按钮 + “换一套”
      Row({ space: 6 }) {
        Button(this.paperId === '' ? '打开' : '去考试')
          .layoutWeight(1)
          .height(30)
          .fontSize(12)
          .fontColor($r('app.color.text_on_primary'))
          .backgroundColor($r('app.color.brand_primary'))
          .onClick(() => {
            // 拉起应用的 EntryAbility，params 由应用解析
            postCardAction(this, {
              action: 'router',
              abilityName: 'EntryAbility',
              params: { source: 'recommendCard', target: 'exam', paperId: this.paperId }
            })
          })

        Text('换一套')
          .height(30)
          .padding({ left: 8, right: 8 })
          .fontSize(11)
          .fontColor($r('app.color.brand_primary'))
          .borderRadius(15)
          .backgroundColor($r('app.color.card_row_bg'))
          .onClick(() => {
            // 向提供方发送消息，由提供方推送更新数据
            postCardAction(this, {
              action: 'message',
              params: { actionName: 'refresh' }
            })
          })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .alignItems(HorizontalAlign.Start)
    .backgroundImage($r('app.media.card_bg_square'))
    .backgroundImageSize(ImageSize.Cover)
  }
}
