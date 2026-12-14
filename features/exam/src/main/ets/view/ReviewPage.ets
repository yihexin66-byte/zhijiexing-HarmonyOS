// 逐题回顾页（View 层，根栈注册的沉浸式页面）— 实训 8-4 协作卡 F 还原 sm；实训 8-5 协作卡 E 增加 lg 双栏
//
// 【只换外观、不动逻辑】
//   零业务判断不变：成绩摘要、可见题目、只看错题开关、题号与解析文案全部来自 ReviewViewModel；
//   onReady 从路由参数取场次号交给 ViewModel 的写法不变（场次号另存一份供失败重试调用原加载方法）；
//   元素一律使用 common 组件：TitleBar（返回态）、EmptyState（NO_WRONG / LOAD_FAILED / LOADING）。
//   AssistantEntry 重建 key 机制：工程主线无 AssistantEntry 组件（项目7 功能未在本线），
//   按稿渲染为纯展示虚位占位（ReviewQuestionCard 内），无状态、无重建逻辑可保留。
// 【8-5 卡E】断点只读：md 无画板沿用 sm；只做 lg——左栏 300 宽题号导航卡（卷名、得分/答对、
//   只看错题开关、题号网格：当前浏览 CURRENT、其余按对错 CORRECT / WRONG），
//   点题号让右侧题目列表 scrollToIndex 滚到该题；右栏为题目列表；悬浮 AI 入口位置不变。
//   只看错题事件仍只转发 ViewModel，列表/摘要块抽 @Builder 与 sm 共用。
import { TitleBar, EmptyState, EmptyKind, Typography,
  AnswerCardCell, CellState, BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { ReviewQuestionDetail } from '@zhititong/common'
import { SavedQuestion, SavedQuestionStore, StateKeys } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { ReviewViewModel } from '../viewModel/ReviewViewModel'
import { ReviewQuestionCard } from './ReviewQuestionCard'

// lg 题号导航网格：五列、格子 44（与 AnswerCardCell 固定尺寸一致）
const NAV_COLUMNS: number = 5
const NAV_CELL_SIZE: number = 44
const NAV_CELL_GAP: number = 8

@ComponentV2
export struct ReviewPage {
  @Local viewModel: ReviewViewModel = new ReviewViewModel()
  @Local savedStore: SavedQuestionStore = PersistenceV2.connect(SavedQuestionStore, StateKeys.SAVED_QUESTIONS, () => new SavedQuestionStore())!

  // 场次号（onReady 取参留存：LOAD_FAILED 的 onRetry 重新调用页面原来的加载方法）
  @Local attemptId: string = ''

  // 断点（只读）：8-5 卡E 只做 lg 双栏，sm / md 保持 8-4 单列外观
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // lg 左栏题号导航高亮：当前浏览题在可见列表中的下标（onScrollIndex 更新 + 点题号同步）
  @Local currentIndex: number = 0

  // 右侧题目列表滚动器：lg 点题号 scrollToIndex 用（sm 同一实例，行为不变）
  private scroller: Scroller = new Scroller()

  // onReady 拿到的路由上下文：TitleBar 返回用它的栈 pop，等价于原系统标题栏返回
  private navCtx: NavDestinationContext | undefined = undefined

  /**
   * lg 题号导航格子状态：当前浏览 CURRENT，其余按对错 CORRECT / WRONG（判定源与卡片一致）
   */
  private navCellState(index: number, question: ReviewQuestionDetail): CellState {
    if (index === this.currentIndex) {
      return CellState.CURRENT
    }
    return question.isCorrect ? CellState.CORRECT : CellState.WRONG
  }

  /**
   * 导航网格高度按行数伸缩（口径同结果页答题卡）
   */
  private navGridHeight(): number {
    const rows: number = Math.ceil(this.viewModel.getVisibleQuestions().length / NAV_COLUMNS)
    return (rows > 0 ? rows : 1) * (NAV_CELL_SIZE + NAV_CELL_GAP)
  }

  /**
   * 顶部成绩摘要卡（P09 sm：卷名 + 分数·答对，右侧只看错题开关）
   */
  @Builder
  summaryCard() {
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
  }

  /**
   * lg 左栏 300 宽题号导航卡：卷名、得分/答对、只看错题开关、题号网格
   */
  @Builder
  navCard() {
    Column({ space: 12 }) {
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
        .width('100%')

      // "只看错题"开关（与摘要卡同款：事件仍只转发给 ViewModel 过滤）
      Row({ space: 8 }) {
        Text('只看错题')
          .fontSize(Typography.BODY)
          .fontColor($r('app.color.text_primary'))
        Toggle({ type: ToggleType.Switch, isOn: this.viewModel.showWrongOnly })
          .selectedColor($r('app.color.brand_primary'))
          .onChange((isOn: boolean) => {
            this.viewModel.showWrongOnly = isOn
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 题号网格：点题号让右侧列表滚到该题（导航滚动是视图行为，不改数据逻辑）
      Grid() {
        ForEach(this.viewModel.getVisibleQuestions(), (question: ReviewQuestionDetail, index: number) => {
          GridItem() {
            AnswerCardCell({
              index: this.viewModel.getOriginalNumber(question),
              state: this.navCellState(index, question),
              onTap: () => {
                this.currentIndex = index
                this.scroller.scrollToIndex(index)
              }
            })
          }
        }, (question: ReviewQuestionDetail) => question.questionId)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
      .rowsGap(NAV_CELL_GAP)
      .columnsGap(NAV_CELL_GAP)
      .width('100%')
      .height(this.navGridHeight())
      .enableScrollInteraction(false)
    }
    .width(300)
    .height('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_card'))
  }

  /**
   * 题目区（加载中 / 失败 / 空 / 列表）：sm 主体与 lg 右栏共用同一 @Builder
   */
  @Builder
  questionArea() {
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
      List({ space: 12, scroller: this.scroller }) {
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
      // 滚动位置上报（仅供 lg 题号导航高亮当前浏览题；不做任何业务判断）
      .onScrollIndex((start: number, end: number) => {
        this.currentIndex = start
      })
    }
  }

  @Monitor('viewModel.review')
  onReviewLoaded(): void {
    const review = this.viewModel.review
    if (review === undefined) {
      return
    }
    for (let i = 0; i < review.questions.length; i++) {
      const question: ReviewQuestionDetail = review.questions[i]
      if (question.isCorrect) {
        continue
      }
      const snapshot: SavedQuestion = {
        questionId: question.questionId,
        paperName: review.paperName,
        type: question.type,
        content: question.content,
        options: question.options,
        correctAnswer: question.correctAnswer,
        userAnswer: question.userAnswer ?? '',
        analysis: question.analysis,
        savedAt: Date.now()
      }
      this.savedStore.addWrong(snapshot)
    }
  }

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

        if (this.bp.current === Breakpoints.LG) {
          // ========== lg 双栏（卡E）：左 300 题号导航卡，右题目列表撑满剩余宽度 ==========
          Row({ space: 24 }) {
            this.navCard()
            Column() {
              this.questionArea()
            }
            .layoutWeight(1)
            .height('100%')
          }
          .width('100%')
          .layoutWeight(1)
          .alignItems(VerticalAlign.Top)
          .padding({ top: 4 })
        } else {
          // ========== sm / md：8-4 单列外观原样 ==========
          this.summaryCard()
          this.questionArea()
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: this.bp.pick(16, 16, 32), right: this.bp.pick(16, 16, 32) })
      .alignItems(HorizontalAlign.Start)
      .linearGradient({
        angle: 180,
        colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
      })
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
// 系统路由表入口：RouteConstants.Review
// route_map.json 的 buildFunction 指向这里，跳转方只认路由名，不需要 import 本页面
@Builder
export function ReviewPageBuilder() {
  ReviewPage()
}
