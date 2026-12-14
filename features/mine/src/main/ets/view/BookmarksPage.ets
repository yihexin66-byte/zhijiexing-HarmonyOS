import { SavedQuestion, SavedQuestionStore, StateKeys, TitleBar } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct BookmarksPage {
  @Local store: SavedQuestionStore = PersistenceV2.connect(SavedQuestionStore, StateKeys.SAVED_QUESTIONS, () => new SavedQuestionStore())!
  private navCtx: NavDestinationContext | undefined = undefined

  @Builder
  questionCard(item: SavedQuestion) {
    Column({ space: 8 }) {
      Row() {
        Text(item.paperName)
          .fontSize(10)
          .fontColor($r('app.color.accent_purple'))
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .borderRadius(6)
          .backgroundColor($r('app.color.accent_purple_soft'))
        Blank()
        Text('取消收藏')
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .onClick(() => {
            this.store.removeFavorite(item.questionId)
          })
      }
      .width('100%')
      Text(item.content)
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .lineHeight(20)
        .width('100%')
      if (item.correctAnswer !== '') {
        Text(`正确答案：${item.correctAnswer}`)
          .fontSize(10)
          .fontColor($r('app.color.accent_green_deep'))
      }
    }
    .width('100%')
    .padding(14)
    .borderRadius(16)
    .backgroundColor($r('app.color.bg_card'))
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '我的收藏',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })
        if (this.store.favorites.length === 0) {
          Column({ space: 6 }) {
            Text('还没有收藏题目')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text('答题时点击“存疑/收藏”标记，题目会自动出现在这里')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 10 }) {
            ForEach(this.store.favorites, (item: SavedQuestion) => {
              ListItem() {
                this.questionCard(item)
              }
            }, (item: SavedQuestion) => item.questionId)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 20, right: 20, bottom: 24 })
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
      .linearGradient({
        angle: 180,
        colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
      })
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navCtx = context
    })
  }
}

@Builder
export function BookmarksPageBuilder() {
  BookmarksPage()
}
