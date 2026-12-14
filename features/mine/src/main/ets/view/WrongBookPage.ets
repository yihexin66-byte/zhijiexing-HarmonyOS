import { SavedQuestion, SavedQuestionStore, StateKeys, TitleBar } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct WrongBookPage {
  @Local store: SavedQuestionStore = PersistenceV2.connect(SavedQuestionStore, StateKeys.SAVED_QUESTIONS, () => new SavedQuestionStore())!
  private navCtx: NavDestinationContext | undefined = undefined

  @Builder
  questionCard(item: SavedQuestion) {
    Column({ space: 8 }) {
      Row() {
        Text(item.paperName)
          .fontSize(10)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .borderRadius(6)
          .backgroundColor($r('app.color.brand_primary_soft'))
        Blank()
        Text('移除')
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .onClick(() => {
            this.store.removeWrong(item.questionId)
          })
      }
      .width('100%')
      Text(item.content)
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .lineHeight(20)
        .width('100%')
      Row({ space: 12 }) {
        Text(`我的：${item.userAnswer !== '' ? item.userAnswer : '未作答'}`)
          .fontSize(10)
          .fontColor($r('app.color.status_error'))
        Text(`正确：${item.correctAnswer}`)
          .fontSize(10)
          .fontColor($r('app.color.accent_green_deep'))
      }
      .width('100%')
      if (item.analysis !== '') {
        Text(`解析：${item.analysis}`)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .lineHeight(16)
          .width('100%')
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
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
          title: '错题本',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })
        if (this.store.wrongQuestions.length === 0) {
          Column({ space: 6 }) {
            Text('还没有错题')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text('完成考试并查看逐题回顾后，错题会自动收进这里')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 10 }) {
            ForEach(this.store.wrongQuestions, (item: SavedQuestion) => {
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
export function WrongBookPageBuilder() {
  WrongBookPage()
}
