/** 列表中的一套试卷：字段与提供方 CardPaper 一致 */
interface CardPaperItem {
  paperId: string
  title: string
  detail: string
}

@Entry
@ComponentV2
struct RecommendListCard {
  // 变量名与提供方发送的数据字段保持一致
  @Local title: string = '智解星 · 推荐试卷'
  @Local detail: string = '正在加载推荐试卷'
  @Local badge: string = '加载中'
  @Local papers: CardPaperItem[] = []
  @Local dimension: number = 0

  /** 4*4（值为 4）与 6*4（值为 7）属于高卡片 */
  private isTall(): boolean {
    return this.dimension === 4 || this.dimension === 7
  }

  /** 拉起应用；paperId 为空时只打开应用 */
  private openApp(paperId: string): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: { source: 'recommendCard', target: 'exam', paperId: paperId }
    })
  }

  // 头部：状态标记、标题与“换一套”；右侧留给背景插画
  @Builder
  header() {
    Column({ space: 4 }) {
      Text(this.badge)
        .fontSize(10)
        .fontColor($r('app.color.brand_primary'))
        .maxLines(1)

      Row({ space: 8 }) {
        Text(this.papers.length > 0 ? '为你推荐' : this.title)
          .fontSize(this.isTall() ? 18 : 15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .flexShrink(1)

        Text('换一套')
          .height(22)
          .padding({ left: 8, right: 8 })
          .fontSize(10)
          .fontColor($r('app.color.brand_primary'))
          .borderRadius(11)
          .backgroundColor($r('app.color.card_row_bg'))
          .onClick(() => {
            // 向提供方发送消息，由提供方推送更新数据
            postCardAction(this, {
              action: 'message',
              params: { actionName: 'refresh' }
            })
          })
      }

      if (this.isTall()) {
        Text(this.papers.length > 0 ? '点击任意一套，直接开始考试' : this.detail)
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
    }
    .width('68%')
    .height(this.isTall() ? 84 : 44)
    .alignItems(HorizontalAlign.Start)
    .justifyContent(this.isTall() ? FlexAlign.Center : FlexAlign.Start)
  }

  build() {
    Column({ space: 8 }) {
      this.header()

      if (this.papers.length > 0) {
        // 有推荐时：每套试卷一行，各行等分剩余高度，点击整行进入考试
        ForEach(this.papers, (paper: CardPaperItem, index: number) => {
          Row({ space: 10 }) {
            // 序号
            Text(`${index + 1}`)
              .width(22)
              .height(22)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_on_primary'))
              .textAlign(TextAlign.Center)
              .borderRadius(11)
              .backgroundColor($r('app.color.brand_primary'))

            // 试卷名称 + 分类、题数、时长
            Column({ space: 3 }) {
              Text(paper.title)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(paper.detail)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Text('去考试')
              .fontSize(11)
              .fontColor($r('app.color.brand_primary'))
          }
          .width('100%')
          .layoutWeight(1)
          .constraintSize({ maxHeight: 64 })   // 试卷不足时行高不再无限拉伸
          .padding({ left: 10, right: 12 })
          .borderRadius(12)
          .backgroundColor($r('app.color.card_row_bg'))
          .onClick(() => {
            this.openApp(paper.paperId)
          })
        }, (paper: CardPaperItem) => paper.paperId)
      } else {
        // 未登录、加载中、失败、无试卷：头部已显示状态，这里补充说明与“打开智解星”
        if (!this.isTall()) {
          Text(this.detail)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        Blank()
        Button('打开智解星')
          .width('100%')
          .height(32)
          .fontSize(12)
          .fontColor($r('app.color.text_on_primary'))
          .backgroundColor($r('app.color.brand_primary'))
          .onClick(() => {
            this.openApp('')
          })
      }
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .alignItems(HorizontalAlign.Start)
    .backgroundImage(this.isTall() ? $r('app.media.card_bg_tall') : $r('app.media.card_bg_wide'))
    .backgroundImageSize(ImageSize.Cover)
    .backgroundImagePosition(Alignment.TopEnd)
  }
}
