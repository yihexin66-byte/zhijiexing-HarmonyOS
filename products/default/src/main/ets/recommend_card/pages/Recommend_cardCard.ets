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
      // 顶部一行：状态标记 + 文字形式的“换一套”，不占用按钮位置
      Row() {
        Text(this.badge)
          .fontSize(10)
          .fontColor($r('app.color.brand_primary'))
          .maxLines(1)
          .layoutWeight(1)

        Text('换一套')
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 6, top: 2, bottom: 2 })
          .onClick(() => {
            // 向提供方发送消息，由提供方推送更新数据
            postCardAction(this, {
              action: 'message',
              params: { actionName: 'refresh' }
            })
          })
      }
      .width('100%')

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

      // 有推荐试卷时直接进入考试，否则只打开应用
      Button(this.paperId === '' ? '打开智题通' : '去考试')
        .width('100%')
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
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_card'))
  }
}
