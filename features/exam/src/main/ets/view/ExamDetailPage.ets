// 考试模式答题页（View 层）：展示试卷信息、题目内容及选项，支持上下题切换
//
// 【分层职责（View 层）】
//   零业务判断：题号、选中态、题型文案、倒计时文本、已答/存疑判定全部来自 ExamDetailViewModel；
//   事件只转发：选项点击 → vm.selectOption，切题 → vm.prevQuestion / vm.nextQuestion，
//              标记 → vm.toggleFlag，答题卡点号 → vm.jumpTo，切屏 → vm.onTabSwitch；
//   导航留在本层，且只有一个出口：@Monitor 盯着 finishedAttemptId 这盏灯，
//   灯亮则 replacePathByName 跳结果页（用 replace 而非 push，交卷后不允许返回答题页）。
//
// 【8-4 G 卡外观改造】只换视觉、不动逻辑：
//   顶部改为 P06 版式（返回 + 卷名 + 交卷入口 / 题号 + CountdownBadge / ZtProgressBar），
//   选项改 OptionCard（NORMAL/SELECTED 两态，点选语义仍走 vm.selectOption），
//   新增交卷确认弹窗（openCustomDialog，"确认交卷"才调用原 submit('MANUAL')），
//   切屏提示沿用 Toast，只把文案改为设计稿口径。
import { RouteConstants } from '@zhititong/common'
import { OptionItem, QuestionItem } from '@zhititong/common'
import { FontSetting, StateKeys, Typography } from '@zhititong/common'
import { BackgroundMonitor } from '@zhititong/common'
import { Logger } from '@zhititong/common'
import { OptionCard, OptionState } from '@zhititong/common'
import { ZtButton, ButtonKind } from '@zhititong/common'
import { ZtTag, TagTone } from '@zhititong/common'
import { ZtProgressBar } from '@zhititong/common'
import { CountdownBadge } from '@zhititong/common'
import { AnswerCardCell, CellState } from '@zhititong/common'
import { BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { SavedQuestion, SavedQuestionStore } from '@zhititong/common'
import { PersistenceV2, AppStorageV2 } from '@kit.ArkUI'
import { BusinessError } from '@kit.BasicServicesKit'
import { ApplicationStateChangeCallback } from '@kit.AbilityKit'
import { ExamDetailViewModel } from '../viewModel/ExamDetailViewModel'

// 工程日志口径：文件顶层 const，标签取文件主体名（struct 与 class 通吃、无实例开销）
const logger: Logger = new Logger('ExamDetailPage')

/**
 * 应用前后台监听器：防作弊 Toast 的触发点。
 * 说明：@Monitor 会在退后台瞬间（count 自增时）同步触发，此时 UI 已不可见，Toast 弹不出；
 * NavDestination.onShown 在应用回前台时也不会触发。因此挂应用级
 * applicationStateChange 监听，在 onApplicationForeground（回到前台）后再弹提示。
 */
class ForegroundWatcher extends ApplicationStateChangeCallback {
  // 回前台时要执行的动作（由页面注入，避免 watcher 反向依赖 struct）
  private onForegroundAction: () => void = () => {}

  setAction(action: () => void): void {
    this.onForegroundAction = action
  }

  onApplicationForeground(): void {
    this.onForegroundAction()
  }

  onApplicationBackground(): void {
    // 退后台无需处理：计数已由 EntryAbility.onBackground 上报
  }
}

@ComponentV2
export struct ExamDetailPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // NavDestination 上下文：TitleBar 式返回用 navCtx.pathStack.pop()（系统标题栏返回的等价替代）
  private navCtx: NavDestinationContext | undefined = undefined

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: ExamDetailViewModel = new ExamDetailViewModel()

  // 全局字号设置：与"我的"页 connect 同一个 key、同一个实例
  // 仅题干与选项消费该偏移量；倒计时、按钮、进度、答题卡等保持固定字号
  @Local font: FontSetting = PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting())!
  @Local savedStore: SavedQuestionStore = PersistenceV2.connect(SavedQuestionStore, StateKeys.SAVED_QUESTIONS, () => new SavedQuestionStore())!

  // 切后台监视器：与 EntryAbility connect 同一个 key、同一个实例
  @Local monitor: BackgroundMonitor = AppStorageV2.connect(BackgroundMonitor, StateKeys.BACKGROUND_MONITOR,
    () => new BackgroundMonitor())!

  // 答题卡半模态面板开合
  @Local showCard: boolean = false

  // 断点（只读，8-5 卡D）：sm/md 半模态答题卡；lg 左右两栏 + 360 宽常驻答题卡
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // 交卷确认弹窗句柄（openCustomDialog 返回的 id，用于关闭）
  private dialogId: number = -1

  // 题目区滚动控制器：切题时回到题首，避免沿用上一题的滚动偏移
  private questionScroller: Scroller = new Scroller()

  // 应用前后台监听（aboutToAppear 注册 / aboutToDisappear 注销）
  private foregroundWatcher: ForegroundWatcher = new ForegroundWatcher()

  aboutToAppear(): void {
    this.foregroundWatcher.setAction(() => {
      this.notifySwitchCount()
    })
    const context = this.getUIContext().getHostContext()
    if (context !== undefined) {
      context.getApplicationContext().on('applicationStateChange', this.foregroundWatcher)
    }
  }

  // 页面销毁兜底：定时器必须清理，否则离开页面后仍会 tick
  aboutToDisappear(): void {
    const context = this.getUIContext().getHostContext()
    if (context !== undefined) {
      context.getApplicationContext().off('applicationStateChange', this.foregroundWatcher)
    }
    this.viewModel.dispose()
  }

  // onWillDisappear 在导航切换（含被结果页 replace）时触发，是清理定时器的正位
  onWillDisappear(): void {
    this.viewModel.dispose()
  }

  /**
   * 回到前台后弹切后台计数提示（仅考试进行中且已有切出记录时打扰）
   * 弹出失败（如窗口未就绪）降级记 warn，不影响计数与考试流程
   */
  private notifySwitchCount(): void {
    if (!this.monitor.monitoring || this.monitor.count <= 0) {
      return
    }
    try {
      this.getUIContext().getPromptAction().showToast({
        // 8-4 G 卡：文案对齐设计稿 P06（去掉"请专心作答"后缀），逻辑不变
        message: `检测到切出应用，已记录 ${this.monitor.count} 次`,
        duration: 3000
      })
    } catch (e) {
      const error = e as BusinessError
      logger.warn(`切后台提示弹出失败：code=${error.code}, message=${error.message}`)
    }
  }

  /** 存疑题数：逐题问 ViewModel 的既有判定，View 不加业务规则（仅面板展示用计数） */
  private flaggedCount(): number {
    let count = 0
    for (let i = 0; i < this.viewModel.questions.length; i++) {
      if (this.viewModel.isFlagged(i)) {
        count++
      }
    }
    return count
  }

  /** 顶部进度条数值：与原 Progress 的 value/total 同源（当前题序 / 总题数） */
  private progressValue(): number {
    const total = this.viewModel.questions.length
    if (total === 0) {
      return 0
    }
    return (this.viewModel.currentIndex + 1) / total
  }

  /**
   * 答题卡格子状态（判定全部来自 ViewModel）：
   * 当前题蓝框 > 存疑橙 > 已答绿 > 未答灰
   */
  private cellState(index: number): CellState {
    if (index === this.viewModel.currentIndex) {
      return CellState.CURRENT
    }
    if (this.viewModel.isFlagged(index)) {
      return CellState.FLAGGED
    }
    if (this.viewModel.isAnswered(index)) {
      return CellState.ANSWERED
    }
    return CellState.UNANSWERED
  }

  /** 打开交卷确认弹窗（"确认交卷"才会调用原 submit，未点确认不影响考试状态） */
  private openSubmitConfirm(): void {
    try {
      this.getUIContext().getPromptAction().openCustomDialog({
        builder: () => {
          this.submitConfirmDialog()
        },
        autoCancel: true,
        width: '86%',
        alignment: DialogAlignment.Center
      }).then((id: number) => {
        this.dialogId = id
      }).catch((e: BusinessError) => {
        logger.warn(`交卷确认弹窗打开失败：code=${e.code}, message=${e.message}`)
      })
    } catch (e) {
      const error = e as BusinessError
      logger.warn(`交卷确认弹窗不可用：code=${error.code}, message=${error.message}`)
    }
  }

  private closeSubmitConfirm(): void {
    if (this.dialogId < 0) {
      return
    }
    try {
      this.getUIContext().getPromptAction().closeCustomDialog(this.dialogId)
    } catch (e) {
      const error = e as BusinessError
      logger.warn(`交卷确认弹窗关闭失败：code=${error.code}, message=${error.message}`)
    }
    this.dialogId = -1
  }

  /** 交卷确认弹窗（P07-提交确认 版式）：统计四列 + 未答提醒 + 双按钮 */
  @Builder
  submitConfirmDialog() {
    Column({ space: 16 }) {
      Text('确认提交试卷？')
        .fontSize(Typography.TITLE_1)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Row({ space: 8 }) {
        this.ConfirmStat(`${this.viewModel.questions.length}`, '总题数', $r('app.color.text_primary'))
        this.ConfirmStat(`${this.viewModel.getAnsweredCount()}`, '已答', $r('app.color.status_success'))
        this.ConfirmStat(`${this.viewModel.questions.length - this.viewModel.getAnsweredCount()}`, '未答',
          $r('app.color.text_tertiary'))
        this.ConfirmStat(`${this.flaggedCount()}`, '存疑', $r('app.color.status_warning'))
      }
      .width('100%')

      Text(this.viewModel.questions.length - this.viewModel.getAnsweredCount() > 0
        ? `还有 ${this.viewModel.questions.length - this.viewModel.getAnsweredCount()} 题未作答，提交后未答题按 0 分计算。`
        : '所有题目均已作答，确认交卷后开始判分。')
        .fontSize(Typography.BODY_SMALL)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')

      Row({ space: 12 }) {
        ZtButton({
          text: '继续答题',
          kind: ButtonKind.SECONDARY,
          fullWidth: true,
          onTap: () => {
            this.closeSubmitConfirm()
          }
        })
          .layoutWeight(1)

        ZtButton({
          text: '确认交卷',
          kind: ButtonKind.PRIMARY,
          fullWidth: true,
          onTap: () => {
            this.closeSubmitConfirm()
            // 事件只转发：交卷与闸门在 ViewModel；跳转由 finishedAttemptId 信号驱动
            this.viewModel.submit('MANUAL')
          }
        })
          .layoutWeight(1)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(20)
  }

  @Builder
  ConfirmStat(value: string, label: string, valueColor: ResourceColor) {
    Column({ space: 2 }) {
      Text(value)
        .fontSize(Typography.NUMBER_MEDIUM)
        .fontWeight(FontWeight.Bold)
        .fontColor(valueColor)
      Text(label)
        .fontSize(Typography.CAPTION)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
  }

  // 答题卡内容核心（8-5 卡D：sm/md 半模态与 lg 常驻右栏共用同一份 @Builder）
  // withCounts：图例是否带计数（半模态带、lg 常驻不带，计数已在标题行）；
  // inSheet：是否处于半模态面板（标题行让出系统关闭按钮的 56vp、点格子后收起面板）
  @Builder
  answerCardPanel(withCounts: boolean, inSheet: boolean) {
    Column({ space: 12 }) {
      // 面板头：标题在左、已答计数在右。
      // bindSheet 的系统关闭按钮（showClose: true）固定画在右上角，之前计数正好被 ✕ 压住——
      // 这里给标题行留出 56vp 右内边距，把关闭区让出来，两者不再叠在一起
      Row() {
        Text('答题卡')
          .fontSize(Typography.TITLE_1)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text(`已答 ${this.viewModel.getAnsweredCount()}/${this.viewModel.questions.length}`)
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .padding({ right: inSheet ? 56 : 0 })

      // 图例：四态对照（半模态按 P07 带计数；lg 常驻面板计数在标题行，图例只列状态）
      Row({ space: 12 }) {
        this.LegendItem($r('app.color.status_success'),
          withCounts ? `已答 ${this.viewModel.getAnsweredCount()}` : '已答', false)
        this.LegendItem($r('app.color.status_warning'),
          withCounts ? `存疑 ${this.flaggedCount()}` : '存疑', false)
        this.LegendItem($r('app.color.brand_primary'), '当前', true)
        this.LegendItem($r('app.color.bg_secondary'),
          withCounts ? `未答 ${this.viewModel.questions.length - this.viewModel.getAnsweredCount()}` : '未答', false)
      }
      .width('100%')

      Grid() {
        ForEach(this.viewModel.questions, (question: QuestionItem, index: number) => {
          GridItem() {
            AnswerCardCell({
              index: index + 1,
              state: this.cellState(index),
              onTap: () => {
                // 事件只转发：跳题（含边界保护）在 ViewModel
                this.viewModel.jumpTo(index)
                this.questionScroller.scrollEdge(Edge.Top)
                if (inSheet) {
                  this.showCard = false
                }
              }
            })
          }
        }, (question: QuestionItem) => question.id)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr')
      .rowsGap(10)
      .columnsGap(10)
      .width('100%')
      .layoutWeight(1)

      // 面板底部提交入口：与顶部"交卷"同样先进确认弹窗，不直接调 submit
      ZtButton({
        text: '提交试卷',
        kind: ButtonKind.PRIMARY,
        fullWidth: true,
        disabled: this.viewModel.questions.length === 0,
        onTap: () => {
          if (inSheet) {
            this.showCard = false
          }
          this.openSubmitConfirm()
        }
      })
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .padding(16)
  }

  // 答题卡半模态面板（bindSheet 内容，P07 版式）：共用核心 + 半模态参数
  @Builder
  AnswerCardSheet() {
    this.answerCardPanel(true, true)
  }

  @Builder
  LegendItem(color: ResourceColor, label: string, outlined: boolean) {
    Row({ space: 4 }) {
      Column()
        .width(12)
        .height(12)
        .backgroundColor(outlined ? $r('app.color.bg_card') : color)
        .borderRadius(3)
        .borderWidth(outlined ? 1.5 : 0)
        .borderColor(color)
        .borderStyle(BorderStyle.Solid)
      Text(label)
        .fontSize(Typography.CAPTION)
        .fontColor($r('app.color.text_secondary'))
    }
  }

  /** 存疑胶囊按钮（P06：题干卡右上角）——未标=白底灰描边，已标=橙浅底；翻转状态仍只走 vm.toggleFlag */
  @Builder
  FlagPill() {
    Row({ space: 4 }) {
      Image($r('app.media.ic_flag'))
        .width(14)
        .height(14)
        .fillColor(this.viewModel.isCurrentFlagged()
          ? $r('app.color.status_warning') : $r('app.color.text_tertiary'))
      Text(this.viewModel.isCurrentFlagged() ? '已存疑' : '存疑')
        .fontSize(Typography.CAPTION)
        .fontWeight(this.viewModel.isCurrentFlagged() ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.viewModel.isCurrentFlagged()
          ? $r('app.color.status_warning') : $r('app.color.text_secondary'))
    }
    .padding({ left: 10, right: 10, top: 4, bottom: 4 })
    .borderRadius($r('app.float.radius_pill'))
    .backgroundColor(this.viewModel.isCurrentFlagged()
      ? $r('app.color.status_warning_soft') : $r('app.color.bg_card'))
    .borderWidth(this.viewModel.isCurrentFlagged() ? 0 : 1)
    .borderColor($r('app.color.line_divider'))
    .borderStyle(BorderStyle.Solid)
    .onClick(() => {
      // 事件只转发：状态翻转与上报在 ViewModel；收藏快照同步落本地
      const wasFlagged: boolean = this.viewModel.isCurrentFlagged()
      this.viewModel.toggleFlag()
      if (this.viewModel.questions.length > 0) {
        const question: QuestionItem = this.viewModel.questions[this.viewModel.currentIndex]
        if (wasFlagged) {
          this.savedStore.removeFavorite(question.id)
        } else {
          const snapshot: SavedQuestion = {
            questionId: question.id,
            paperName: this.viewModel.paperName,
            type: question.type,
            content: question.content,
            options: question.options,
            correctAnswer: '',
            userAnswer: this.viewModel.answerOf(question.id),
            analysis: '',
            savedAt: Date.now()
          }
          this.savedStore.addFavorite(snapshot)
        }
      }
    })
  }

  // 题目区内容（sm / md / lg 共用）：题干卡 + 选项列表；
  // 8-5：题干卡内边距与题干字号随断点 pick（lg 28 / 18 号，sm md 保持 8-4）
  @Builder
  questionColumn() {
    Column() {
      if (this.viewModel.questions.length === 0) {
        // 开考请求进行中：整卷尚未装载
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color($r('app.color.brand_primary'))
          Text(this.viewModel.errorMessage !== '' ? this.viewModel.errorMessage : '正在开考...')
            .fontSize(Typography.BODY_SMALL)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 12 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        // 题干卡（P06）：题型标签 + 存疑胶囊在卡顶，题干在卡内
        Column() {
          Row() {
            ZtTag({
              text: this.viewModel.getTypeLabel(this.viewModel.questions[this.viewModel.currentIndex].type),
              tone: TagTone.BLUE
            })
            Blank()
            this.FlagPill()
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          // 题干内容（字号偏移沿用全局字号设置；lg 按稿 18 号）
          Text(this.viewModel.questions[this.viewModel.currentIndex].content)
            .fontSize(this.bp.pick(16, 16, 18) + this.font.fontSize)
            .fontColor($r('app.color.text_primary'))
            .lineHeight(26)
            .margin({ top: 12 })
            .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(this.bp.pick(16, 16, 28))
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius($r('app.float.radius_card'))
        .shadow({ radius: 8, color: $r('app.color.card_shadow'), offsetX: 0, offsetY: 2 })

        // 选项列表：OptionCard 未选/已选两态；
        // 选中态与点选语义统一由 ViewModel 的 answers 事实源派生
        // （多选 toggle 与单选替换都由 vm.selectOption 处理，View 不再分 Radio/Checkbox）
        ForEach(this.viewModel.questions[this.viewModel.currentIndex].options, (option: OptionItem) => {
          OptionCard({
            label: option.label,
            content: option.content,
            multiple: this.viewModel.isCurrentMulti(),
            state: this.viewModel.isChecked(option.label) ? OptionState.SELECTED : OptionState.NORMAL,
            fontOffset: this.font.fontSize,
            onTap: () => {
              // 事件只转发：选中语义与实时保存由 ViewModel 处理
              this.viewModel.selectOption(option.label)
            }
          })
            .margin({ top: 12 })
        }, (option: OptionItem) => `${this.viewModel.currentIndex}_${option.label}`)
      }
    }
    .width('100%')
  }

  // 题目区滚动容器（三档共用；sm/md 内边距 16，md 左右 96，lg 由双栏外边距接管）
  @Builder
  questionScroll() {
    Scroll(this.questionScroller) {
      this.questionColumn()
    }
    .width('100%')
    .layoutWeight(1)
    // Scroll 默认居中放置内容；题目区要求从顶部开始排版
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .padding({ left: this.bp.pick(16, 96, 0), right: this.bp.pick(16, 96, 0), top: 0, bottom: 16 })
  }

  // sm / md 布局（8-4 版式；md 仅左右边距 96）
  @Builder
  compactLayout() {
    Column() {
      // ========== 顶部信息区（P06） ==========
      Column() {
        // 首行：返回 + 试卷名 + 交卷入口
        // 原页无返回入口（靠系统标题栏/物理返回），hideTitleBar 后按 navCtx 弹栈等价补回
        Row({ space: 4 }) {
          Image($r('app.media.ic_left'))
            .width(22)
            .height(22)
            .fillColor($r('app.color.text_primary'))
            .onClick(() => {
              this.navCtx?.pathStack.pop()
            })

          Text(this.viewModel.paperName)
            .fontSize(Typography.TITLE_2)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
            .margin({ left: 4 })

          ZtButton({
            text: '交卷',
            kind: ButtonKind.TEXT,
            disabled: this.viewModel.questions.length === 0,
            onTap: () => {
              this.openSubmitConfirm()
            }
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 次行：题号（左，当前号主色强调） + 倒计时胶囊（右，CountdownBadge 自带紧张态换色）
        Row() {
          Text() {
            Span('第 ')
            Span(`${this.viewModel.currentIndex + 1}`)
              .fontSize(Typography.TITLE_1)
              .fontColor($r('app.color.brand_primary'))
              .fontWeight(FontWeight.Bold)
            Span(` / ${this.viewModel.questions.length} 题`)
          }
          .fontSize(Typography.BODY)
          .fontColor($r('app.color.text_secondary'))

          Blank()

          CountdownBadge({ seconds: this.viewModel.remainingSeconds })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ top: 12 })

        // 进度条：整卷装载后才出现（value/total 全是 ViewModel 已有状态，纯展示）
        if (this.viewModel.questions.length > 0) {
          ZtProgressBar({ value: this.progressValue() })
            .margin({ top: 12 })
        }
      }
      .width('100%')
      // 8-5 卡D：md 顶部栏/进度区左右边距 96（折叠屏展开内容居中），sm 保持 16
      .padding({ left: this.bp.pick(16, 96, 16), right: this.bp.pick(16, 96, 16),
        top: 16, bottom: 16 })

      // ========== 中部题目区域（可纵向滚动） ==========
      this.questionScroll()

      // ========== 底部操作区（P06）：答题卡入口 + 上一题 / 下一题 ==========
      Row({ space: 16 }) {
        Column({ space: 2 }) {
          Image($r('app.media.ic_grid'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.brand_primary'))
          Text('答题卡')
            .fontSize(Typography.CAPTION)
            .fontColor($r('app.color.text_secondary'))
        }
        .onClick(() => {
          this.showCard = true
        })

        ZtButton({
          text: '上一题',
          kind: ButtonKind.SECONDARY,
          fullWidth: true,
          disabled: this.viewModel.currentIndex <= 0,
          onTap: () => {
            // 事件只转发：边界保护在 ViewModel
            this.viewModel.prevQuestion()
            this.questionScroller.scrollEdge(Edge.Top)
          }
        })
          .layoutWeight(1)

        ZtButton({
          text: '下一题',
          kind: ButtonKind.PRIMARY,
          fullWidth: true,
          disabled: this.viewModel.currentIndex >= this.viewModel.questions.length - 1,
          onTap: () => {
            // 事件只转发：边界保护在 ViewModel
            this.viewModel.nextQuestion()
            this.questionScroller.scrollEdge(Edge.Top)
          }
        })
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      // 8-5 卡D：md 底部操作栏左右边距 96
      .padding({ left: this.bp.pick(16, 96, 16), right: this.bp.pick(16, 96, 16),
        top: 16, bottom: 16 })
      .backgroundColor($r('app.color.bg_card'))
      .borderWidth({ top: 1 })
      .borderColor($r('app.color.line_divider'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
    // 答题卡半模态面板（sm / md；lg 用常驻右栏，不弹面板）
    .bindSheet($$this.showCard, this.AnswerCardSheet(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      showClose: true
    })
  }

  // lg 布局（P06-平板）：顶部白底栏（无"交卷"）+ 左题目 / 右 360 常驻答题卡
  @Builder
  lgLayout() {
    Column() {
      // ===== 顶部栏：白底 + 下分割线，右侧倒计时（交卷入口收敛到常驻答题卡底部） =====
      Row({ space: 4 }) {
        Image($r('app.media.ic_left'))
          .width(22)
          .height(22)
          .fillColor($r('app.color.text_primary'))
          .onClick(() => {
            this.navCtx?.pathStack.pop()
          })

        Text(this.viewModel.paperName)
          .fontSize(Typography.TITLE_2)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
          .margin({ left: 4 })

        CountdownBadge({ seconds: this.viewModel.remainingSeconds })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding(16)
      .backgroundColor($r('app.color.bg_card'))
      .borderWidth({ bottom: 1 })
      .borderColor($r('app.color.line_divider'))

      // ===== 主体两栏：间距 24、边距 20/32 =====
      Row({ space: 24 }) {
        // 左栏：题号 + 进度条一行、题目区、翻题按钮靠右
        Column({ space: 12 }) {
          Row({ space: 16 }) {
            Text() {
              Span('第 ')
              Span(`${this.viewModel.currentIndex + 1}`)
                .fontSize(Typography.TITLE_1)
                .fontColor($r('app.color.brand_primary'))
                .fontWeight(FontWeight.Bold)
              Span(` / ${this.viewModel.questions.length} 题`)
            }
            .fontSize(Typography.BODY)
            .fontColor($r('app.color.text_secondary'))

            ZtProgressBar({ value: this.progressValue() })
              .layoutWeight(1)
          }
          .width('100%')

          this.questionScroll()

          Row({ space: 12 }) {
            Blank()
            ZtButton({
              text: '上一题',
              kind: ButtonKind.SECONDARY,
              fullWidth: true,
              disabled: this.viewModel.currentIndex <= 0,
              onTap: () => {
                this.viewModel.prevQuestion()
                this.questionScroller.scrollEdge(Edge.Top)
              }
            })
              .width(160)

            ZtButton({
              text: '下一题',
              kind: ButtonKind.PRIMARY,
              fullWidth: true,
              disabled: this.viewModel.currentIndex >= this.viewModel.questions.length - 1,
              onTap: () => {
                this.viewModel.nextQuestion()
                this.questionScroller.scrollEdge(Edge.Top)
              }
            })
              .width(160)
          }
          .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        // 右栏：360 宽常驻答题卡（与半模态共用 answerCardPanel，图例不带计数）
        Column() {
          this.answerCardPanel(false, false)
        }
        .width(360)
        .height('100%')
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius($r('app.float.radius_card'))
      }
      .width('100%')
      .layoutWeight(1)
      .alignItems(VerticalAlign.Top)
      .padding({ left: 32, right: 32, top: 20, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }

  build() {
    NavDestination() {
      // 一多写法③：结构不同用 if 切 @Builder——lg 双栏 + 常驻答题卡，sm / md 沿用 8-4 版式
      if (this.bp.current === Breakpoints.LG) {
        this.lgLayout()
      } else {
        this.compactLayout()
      }
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      // onReady 每次导航进入只触发一次：存上下文供返回弹栈，再取路由参数（paperId）开考/续考
      this.navCtx = context
      // SDK 中 NavPathInfo.param 声明为 unknown（ArkTS 禁止 unknown 类型），故按契约强转为 string
      const paperId = context.pathInfo?.param as string
      this.viewModel.startExam(paperId === undefined ? '' : paperId)
    })
  }

  // 交卷完成信号灯：灯亮则携带场次号跳结果页
  // replace 而非 push——交卷后不允许返回答题页
  @Monitor('viewModel.finishedAttemptId')
  onFinished(): void {
    if (this.viewModel.finishedAttemptId !== '') {
      this.pageStack.replacePathByName(RouteConstants.ANSWER_RESULT, this.viewModel.finishedAttemptId)
    }
  }

  // 切屏计数增长 → 如实上报给后端，由服务端裁决；服务端判"强制交卷"则立即交卷
  @Monitor('monitor.count')
  onSwitchCountChanged(): void {
    if (this.monitor.count > 0) {
      this.viewModel.onTabSwitch(this.monitor.count)
    }
  }
}
// 系统路由表入口：RouteConstants.ExamDetail
// route_map.json 的 buildFunction 指向这里，跳转方只认路由名，不需要 import 本页面
@Builder
export function ExamDetailPageBuilder() {
  ExamDetailPage()
}
