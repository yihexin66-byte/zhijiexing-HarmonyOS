// 答题结果页（View 层）— 实训 8-4 协作卡 F 还原 sm；实训 8-5 协作卡 E 增加 lg 双栏
//
// 【只换外观、不动逻辑】
//   结果数据仍全部来自 ResultViewModel：loadResult 时机（onReady 取场次号）不变、
//   getPassedLabel/showCertificate 文案与开关沿用；"查看逐题解析"带场次号 push 根栈、
//   "重新刷题" pop 回答题页的导航写法原样保留（按钮换成 ZtButton，onClick 内容一字未动）。
//   元素一律使用 common 组件：TitleBar（返回态）、ZtTag、ZtButton、AnswerCardCell（CORRECT/WRONG）。
//   通过/未通过分别用 badge_pass / badge_fail；得分按稿取色（通过主色蓝 / 未通过红）。
//   AI 助教入口：工程主线无 AssistantEntry（项目7 功能未在本线），按稿渲染为纯展示虚位占位。
//   AnswerCell.ets 不再引用（不删除）。
// 【8-5 卡E】断点只读：摘要卡 / 提示条 / AI 行 / 答题情况卡 / 底部按钮组各自抽成 @Builder，
//   sm（含 md，画板无 md 版沿用 sm）单列外观与 8-4 完全一致；lg 双栏：左栏 440 宽放摘要卡 +
//   提示条 + AI 行 + 弹性留白 + 底部两按钮（不再显示贴底操作栏），右栏"答题情况"卡撑满剩余宽高。
import { RouteConstants, AnswerItem, TitleBar, ZtTag, TagTone, ZtButton, ButtonKind, Typography,
  formatDuration, submitTypeLabel, BackgroundMonitor, StateKeys, AnswerCardCell, CellState,
  BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { AppStorageV2 } from '@kit.ArkUI'
import { ResultViewModel } from '../viewModel/ResultViewModel'

// 结果页答题卡：五列、格子 44（与 AnswerCardCell 固定尺寸一致，行数随题量伸缩）
const CARD_COLUMNS: number = 5
const CARD_CELL_SIZE: number = 44
const CARD_CELL_GAP: number = 10

@ComponentV2
export struct AnswerResultPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: ResultViewModel = new ResultViewModel()

  // 本场场次号（onReady 取参后留存，供"查看逐题解析"带参跳转）
  @Local attemptId: string = ''

  // 切后台监视器：与 ResultViewModel 连的是同一运行态单例，只读取格数展示（P08 第四列"N 次"）
  @Local monitor: BackgroundMonitor =
    AppStorageV2.connect(BackgroundMonitor, StateKeys.BACKGROUND_MONITOR, () => new BackgroundMonitor())!

  // 断点（只读）：8-5 卡E 只做 lg 双栏，sm / md 保持 8-4 单列外观
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // onReady 拿到的路由上下文：TitleBar 返回用它的栈 pop（原页面隐藏标题栏无返回，按稿补返回入口，行为同系统返回）
  private navCtx: NavDestinationContext | undefined = undefined

  /**
   * 答题卡格子状态映射（展示态换算，判定源与 ViewModel getCellColor 同字段）：
   * 未答 UNANSWERED / 答对 CORRECT / 答错 WRONG
   */
  private cellState(answer: AnswerItem): CellState {
    if (!answer.answered) {
      return CellState.UNANSWERED
    }
    return answer.correct ? CellState.CORRECT : CellState.WRONG
  }

  /**
   * 答对题数（P08 画板"答对 30 / 35"摘要，纯展示统计）
   */
  private correctCount(): number {
    return this.viewModel.result.answers.filter((answer: AnswerItem) => answer.correct).length
  }

  /**
   * 网格高度按行数伸缩：写死单行高会把 30~35 题的后面几行切掉
   */
  private gridHeight(): number {
    const rows: number = Math.ceil(this.viewModel.result.answers.length / CARD_COLUMNS)
    return (rows > 0 ? rows : 1) * (CARD_CELL_SIZE + CARD_CELL_GAP)
  }

  // ========== 共用块（sm 与 lg 同一份 @Builder，逻辑零改动） ==========

  /**
   * 结果卡：得分 + 徽章 + 通过标签 + 四列统计
   */
  @Builder
  resultCard() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 8 }) {
          Row({ space: 4 }) {
            Text(`${this.viewModel.result.score}`)
              .fontSize(Typography.NUMBER_LARGE)
              .fontWeight(FontWeight.Bold)
              // 按 P08 画板取色：通过主色蓝 / 未通过红
              .fontColor(this.viewModel.result.passed
                ? $r('app.color.brand_primary') : $r('app.color.status_error'))
            Text('分')
              .fontSize(Typography.BODY_SMALL)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(VerticalAlign.Bottom)

          ZtTag({
            text: this.viewModel.getPassedLabel(),
            tone: this.viewModel.result.passed ? TagTone.GREEN : TagTone.RED
          })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 通过 / 未通过徽章位图
        Image(this.viewModel.result.passed
          ? $r('app.media.badge_pass') : $r('app.media.badge_fail'))
          .width(88)
          .height(88)
          .objectFit(ImageFit.Contain)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Divider().strokeWidth(0.5).color($r('app.color.line_divider'))

      // 四列统计：及格线 / 用时 / 交卷方式 / 切屏
      Row() {
        Column({ space: 4 }) {
          Text(`${this.viewModel.result.passScore}`)
            .fontSize(Typography.TITLE_2)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('及格线').fontSize(Typography.CAPTION).fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1).alignItems(HorizontalAlign.Start)

        Column({ space: 4 }) {
          Text(formatDuration(this.viewModel.result.usedTime))
            .fontSize(Typography.TITLE_2)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('用时').fontSize(Typography.CAPTION).fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1).alignItems(HorizontalAlign.Start)

        Column({ space: 4 }) {
          Text(submitTypeLabel(this.viewModel.result.submitType))
            .fontSize(Typography.TITLE_2)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('交卷方式').fontSize(Typography.CAPTION).fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1.2).alignItems(HorizontalAlign.Start)

        Column({ space: 4 }) {
          Text(`${this.monitor.count} 次`)
            .fontSize(Typography.TITLE_2)
            .fontWeight(FontWeight.Bold)
            // 按稿：切屏 0 次常规色，>0 红
            .fontColor(this.monitor.count > 0
              ? $r('app.color.status_error') : $r('app.color.text_primary'))
          Text('切屏').fontSize(Typography.CAPTION).fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1).alignItems(HorizontalAlign.End)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_card'))
  }

  /**
   * 提示条：通过=绿（证书已生成，showCertificate 开关不变）；未通过=橙（差距提醒）
   */
  @Builder
  tipBanner() {
    if (this.viewModel.showCertificate()) {
      Row({ space: 10 }) {
        Image($r('app.media.ic_award'))
          .width(22)
          .height(22)
          .fillColor($r('app.color.status_success'))
        Text('电子证书已生成，可在“我的 › 我的证书”查看')
          .fontSize(Typography.BODY_SMALL)
          .fontColor($r('app.color.status_success'))
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding(14)
      .backgroundColor($r('app.color.status_success_soft'))
      .borderRadius($r('app.float.radius_md'))
    } else {
      Row({ space: 10 }) {
        Image($r('app.media.ic_info'))
          .width(22)
          .height(22)
          .fillColor($r('app.color.status_warning'))
        Text(`距离及格还差 ${this.viewModel.result.passScore - this.viewModel.result.score} 分，先看看错题解析再来一次`)
          .fontSize(Typography.BODY_SMALL)
          .fontColor($r('app.color.status_warning'))
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding(14)
      .backgroundColor($r('app.color.status_warning_soft'))
      .borderRadius($r('app.float.radius_md'))
    }
  }

  /**
   * AI 助教占位（工程无 AssistantEntry，按稿纯展示）
   */
  @Builder
  aiRow() {
    Row({ space: 12 }) {
      Text('对结果有疑问？')
        .fontSize(Typography.BODY)
        .fontColor($r('app.color.text_secondary'))
        .layoutWeight(1)
      Text('AI 助教 · 系统组件')
        .fontSize(Typography.BODY_SMALL)
        .fontColor($r('app.color.brand_primary'))
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .borderRadius($r('app.float.radius_pill'))
        .border({ width: 1, color: $r('app.color.brand_primary'), style: BorderStyle.Dashed })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 答题情况卡：标题 + 图例 + 五列格子（lg 下高度撑满所在右栏）
   */
  @Builder
  answerCardGroup() {
    Column({ space: 12 }) {
      Row() {
        Text('答题情况')
          .fontSize(Typography.TITLE_1)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text(`答对 ${this.correctCount()} / ${this.viewModel.result.answers.length}`)
          .fontSize(Typography.BODY_SMALL)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 6 }) {
        Column().width(10).height(10).borderRadius(3)
          .backgroundColor($r('app.color.status_success'))
        Text('答对').fontSize(Typography.CAPTION).fontColor($r('app.color.text_secondary'))
          .margin({ right: 12 })
        Column().width(10).height(10).borderRadius(3)
          .backgroundColor($r('app.color.status_error'))
        Text('答错').fontSize(Typography.CAPTION).fontColor($r('app.color.text_secondary'))
          .margin({ right: 12 })
        Column().width(10).height(10).borderRadius(3)
          .backgroundColor($r('app.color.bg_secondary'))
        Text('未答').fontSize(Typography.CAPTION).fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Grid() {
        ForEach(this.viewModel.result.answers, (answer: AnswerItem, index: number) => {
          GridItem() {
            AnswerCardCell({
              index: index + 1,
              state: this.cellState(answer)
            })
          }
        }, (answer: AnswerItem) => answer.questionId)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
      .rowsGap(CARD_CELL_GAP)
      .columnsGap(CARD_CELL_GAP)
      .width('100%')
      .height(this.gridHeight())
      .enableScrollInteraction(false)
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_card'))
    // lg：右栏撑满剩余高度；sm / md 保持内容自然高度（minHeight 0 即不设限）
    .constraintSize({ minHeight: this.bp.current === Breakpoints.LG ? '100%' : 0 })
  }

  /**
   * 底部按钮组（导航逻辑原样保留）；外层留白由使用处决定，sm 贴底栏 / lg 左栏底部共用
   */
  @Builder
  actionButtons() {
    Row({ space: 12 }) {
      // 查看逐题解析：带场次号 push 到根栈回顾页
      ZtButton({
        text: '查看逐题解析',
        kind: ButtonKind.SECONDARY,
        fullWidth: true,
        onTap: () => {
          this.pageStack.pushPathByName(RouteConstants.REVIEW, this.attemptId)
        }
      })
        .layoutWeight(1)

      // 重新刷题：弹出结果页，回到答题页重新作答（按记录跳转的完整逻辑项目 6 接入数据后实现）
      ZtButton({
        text: '重新刷题',
        kind: ButtonKind.PRIMARY,
        fullWidth: true,
        onTap: () => {
          this.pageStack.pop()
        }
      })
        .layoutWeight(1)
    }
    .width('100%')
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '考试成绩',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })

        if (this.bp.current === Breakpoints.LG) {
          // ========== lg 双栏（卡E）：左 440 摘要栏，右答题情况撑满剩余宽高，无贴底操作栏 ==========
          Row({ space: 24 }) {
            Column({ space: 16 }) {
              this.resultCard()
              this.tipBanner()
              this.aiRow()
              // 弹性留白：按钮组压到左栏底部
              Blank()
              this.actionButtons()
            }
            .width(440)
            .height('100%')
            .alignItems(HorizontalAlign.Start)

            Column() {
              this.answerCardGroup()
            }
            .layoutWeight(1)
            .height('100%')
          }
          .width('100%')
          .layoutWeight(1)
          .alignItems(VerticalAlign.Top)
          .padding({ left: 32, right: 32, top: 16, bottom: 16 })
        } else {
          // ========== sm / md：8-4 单列外观原样 ==========
          Scroll() {
            Column({ space: 16 }) {
              this.resultCard()
              this.tipBanner()
              this.aiRow()
              this.answerCardGroup()
            }
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 16 })
            .constraintSize({ minHeight: '100%' })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .layoutWeight(1)
          .align(Alignment.Top)
          .scrollBar(BarState.Off)

          // 底部按钮组行（导航逻辑原样保留）
          Column() {
            this.actionButtons()
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 16 })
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
      // onReady 取路由参数（交卷时点灯传下来的场次号），按场次号拉真实判分与答题卡
      // SDK 中 NavPathInfo.param 声明为 unknown（ArkTS 禁止 unknown 类型），故按契约强转为 string
      const attemptId = context.pathInfo?.param as string
      this.attemptId = attemptId === undefined ? '' : attemptId
      this.viewModel.loadResult(this.attemptId)
    })
  }
}
// 系统路由表入口：RouteConstants.AnswerResult
// route_map.json 的 buildFunction 指向这里，跳转方只认路由名，不需要 import 本页面
@Builder
export function AnswerResultPageBuilder() {
  AnswerResultPage()
}
