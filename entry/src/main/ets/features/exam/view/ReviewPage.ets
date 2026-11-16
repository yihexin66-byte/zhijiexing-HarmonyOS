// 逐题回顾页（View 层，根栈注册的沉浸式页面）— 实训 8-4 协作卡 F，按设计稿 P09 手机 sm 还原
//
// 【只换外观、不动逻辑】
//   零业务判断不变：成绩摘要、可见题目、只看错题开关、题号与解析文案全部来自 ReviewViewModel；
//   onReady 从路由参数取场次号交给 ViewModel 的写法不变（场次号另存一份供失败重试调用原加载方法）；
//   元素一律使用 common 组件：TitleBar（返回态）、EmptyState（NO_WRONG / LOAD_FAILED / LOADING）。
//   AssistantEntry 重建 key 机制：工程主线无 AssistantEntry 组件（项目7 功能未在本线），
//   按稿渲染为纯展示虚位占位（ReviewQuestionCard 内），无状态、无重建逻辑可保留。
import { TitleBar, EmptyState, EmptyKind, Typography } from '@zhititong/common'
import { ReviewQuestionDetail } from '../service/ExamService'
import { ReviewViewModel } from '../viewModel/ReviewViewModel'
import { ReviewQuestionCard } from './ReviewQuestionCard'

@ComponentV2
export struct ReviewPage {
  @Local viewModel: ReviewViewModel = new ReviewViewModel()

  // 场次号（onReady 取参留存：LOAD_FAILED 的 onRetry 重新调用页面原来的加载方法）
  @Local attemptId: string = ''

  // onReady 拿到的路由上下文：TitleBar 返回用它的栈 pop，等价于原系统标题栏返回
  private navCtx: NavDestinationContext | undefined = undefined

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '逐题解析',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })

        // ===== 顶部成绩摘要卡（P09：卷名 + 分数·答对，右侧只看错题开关） =====
        Row({ space: 12 }) {
          Column({ space: 4 }) {
            Text(this.viewModel.review?.paperName ?? '')
              .fontSize(Typography.TITLE_2)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .maxLines(2)
              .wordBreak(WordBreak.BREAK_WORD)
              .width('100%')

            Text(`${this.viewModel.review?.score ?? 0} 分 · 答对 ${this.viewModel.getCorrectCount()} / ${this.viewModel.review?.questions.length ?? 0}`)
              .fontSize(Typography.BODY_SMALL)
              .fontColor($r('app.color.text_secondary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          // "只看错题"开关（系统 Toggle，事件仍只转发给 ViewModel 过滤）
          Row({ space: 8 }) {
            Text('只看错题')
              .fontSize(Typography.BODY)
              .fontColor($r('app.color.text_primary'))
            Toggle({ type: ToggleType.Switch, isOn: this.viewModel.showWrongOnly })
              .selectedColor($r('app.color.brand_primary'))
              .onChange((isOn: boolean) => {
                // 事件只转发：过滤逻辑在 ViewModel
                this.viewModel.showWrongOnly = isOn
              })
          }
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius($r('app.float.radius_card'))
        .alignItems(VerticalAlign.Center)

        // ===== 题目列表 =====
        if (this.viewModel.loading) {
          Column() {
            EmptyState({ kind: EmptyKind.LOADING })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.errorMessage !== '') {
          // 加载失败：LOAD_FAILED，onRetry 重新调用页面原来的加载方法
          Column() {
            EmptyState({
              kind: EmptyKind.LOAD_FAILED,
              onRetry: () => {
                this.viewModel.loadReview(this.attemptId)
              }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.getVisibleQuestions().length === 0) {
          // 只看错题且没有错题：NO_WRONG（其余空列表场景给原口径文案）
          Column() {
            EmptyState({
              kind: EmptyKind.NO_WRONG,
              message: this.viewModel.showWrongOnly ? '' : '没有需要展示的题目'
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 12 }) {
            ForEach(this.viewModel.getVisibleQuestions(), (question: ReviewQuestionDetail) => {
              ListItem() {
                ReviewQuestionCard({
                  question: question,
                  // 只看错题时题号仍取整卷序号
                  number: this.viewModel.getOriginalNumber(question),
                  viewModel: this.viewModel
                })
              }
            }, (question: ReviewQuestionDetail) => question.questionId)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .padding({ top: 12, bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16 })
      .alignItems(HorizontalAlign.Start)
      .backgroundColor($r('app.color.bg_page'))
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.bg_page'))
    .onReady((context: NavDestinationContext) => {
      this.navCtx = context
      // 导航职责留在 View 层：onReady 取路由参数（场次号）后交给 ViewModel
      // SDK 中 NavPathInfo.param 声明为 unknown（ArkTS 禁止 unknown 类型），故按契约强转为 string
      const attemptId = context.pathInfo?.param as string
      this.attemptId = attemptId === undefined ? '' : attemptId
      this.viewModel.loadReview(this.attemptId)
    })
  }
}
