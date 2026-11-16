// 考试模式答题页（View 层）：展示试卷信息、题目内容及选项，支持上下题切换
//
// 【分层职责（View 层）】
//   零业务判断：题号、选中态、题型文案、倒计时文本、已答/存疑判定全部来自 ExamDetailViewModel；
//   事件只转发：选项点击 → vm.selectOption，切题 → vm.prevQuestion / vm.nextQuestion，
//              标记 → vm.toggleFlag，答题卡点号 → vm.jumpTo，切屏 → vm.onTabSwitch；
//   导航留在本层，且只有一个出口：@Monitor 盯着 finishedAttemptId 这盏灯，
//   灯亮则 replacePathByName 跳结果页（用 replace 而非 push，交卷后不允许返回答题页）。
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { OptionItem, QuestionItem } from '@zhititong/common'
import { formatCountdown } from '@zhititong/common'
import { FontSetting, StateKeys } from '@zhititong/common'
import { BackgroundMonitor } from '@zhititong/common'
import { Logger } from '@zhititong/common'
import { PersistenceV2, AppStorageV2 } from '@kit.ArkUI'
import { BusinessError } from '@kit.BasicServicesKit'
import { ApplicationStateChangeCallback } from '@kit.AbilityKit'
import { ExamDetailViewModel } from '../viewModel/ExamDetailViewModel'

// 工程日志口径：文件顶层 const，标签取文件主体名（struct 与 class 通吃、无实例开销）
const logger: Logger = new Logger('ExamDetailPage')

// 答题卡格子尺寸（面板内五列排布）
const CARD_CELL_SIZE: number = 48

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

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: ExamDetailViewModel = new ExamDetailViewModel()

  // 全局字号设置：与"我的"页 connect 同一个 key、同一个实例
  // 仅题干与选项消费该偏移量；倒计时、按钮、进度、答题卡等保持固定字号
  @Local font: FontSetting = PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting())!

  // 切后台监视器：与 EntryAbility connect 同一个 key、同一个实例
  @Local monitor: BackgroundMonitor = AppStorageV2.connect(BackgroundMonitor, StateKeys.BACKGROUND_MONITOR,
    () => new BackgroundMonitor())!

  // 答题卡半模态面板开合
  @Local showCard: boolean = false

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
        message: `检测到切出应用，已记录 ${this.monitor.count} 次，请专心作答`,
        duration: 3000
      })
    } catch (e) {
      const error = e as BusinessError
      logger.warn(`切后台提示弹出失败：code=${error.code}, message=${error.message}`)
    }
  }

  /**
   * 答题卡格子底色：橙=存疑 / 绿=已答 / 灰=未答（判定全部来自 ViewModel）
   */
  private cardBackground(index: number): ResourceColor {
    if (this.viewModel.isFlagged(index)) {
      return CommonConstants.COLOR_WARN
    }
    if (this.viewModel.isAnswered(index)) {
      return CommonConstants.COLOR_SUCCESS
    }
    return CommonConstants.COLOR_TEXT_HINT
  }

  // 答题卡面板（bindSheet 半模态）：Grid 渲染全卷题号，点击直达该题
  @Builder
  AnswerCardSheet() {
    Column({ space: CommonConstants.SPACE_M }) {
      // 面板头：标题在左、已答计数在右。
      // bindSheet 的系统关闭按钮（showClose: true）固定画在右上角，之前计数正好被 ✕ 压住——
      // 这里给标题行留出 56vp 右内边距，把关闭区让出来，两者不再叠在一起
      Row() {
        Text('答题卡')
          .fontSize(CommonConstants.FONT_SUBTITLE)
          .fontWeight(FontWeight.Bold)
          .fontColor(CommonConstants.COLOR_TEXT_MAIN)
        Blank()
        Text(`已答 ${this.viewModel.getAnsweredCount()}/${this.viewModel.questions.length}`)
          .fontSize(CommonConstants.FONT_CAPTION)
          .fontColor(CommonConstants.COLOR_TEXT_SUB)
      }
      .width('100%')
      .padding({ right: 56 })

      Grid() {
        ForEach(this.viewModel.questions, (question: QuestionItem, index: number) => {
          GridItem() {
            Column() {
              Text(`${index + 1}`)
                .fontSize(CommonConstants.FONT_BODY)
                .fontColor($r('app.color.text_on_primary'))
                .fontWeight(FontWeight.Bold)
            }
            .width(CARD_CELL_SIZE)
            .height(CARD_CELL_SIZE)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.cardBackground(index))
            .borderRadius(CommonConstants.RADIUS_CELL)
            // 蓝框=当前题
            .borderWidth(index === this.viewModel.currentIndex ? 2 : 0)
            .borderColor(CommonConstants.COLOR_PRIMARY)
            .borderStyle(BorderStyle.Solid)
            .onClick(() => {
              // 事件只转发：跳题（含边界保护）在 ViewModel
              this.viewModel.jumpTo(index)
              this.questionScroller.scrollEdge(Edge.Top)
              this.showCard = false
            })
          }
        }, (question: QuestionItem) => question.id)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
      .rowsGap(CommonConstants.SPACE_M)
      .columnsGap(CommonConstants.SPACE_M)
      .width('100%')
      .layoutWeight(1)

      // 图例：四态对照
      Row({ space: CommonConstants.SPACE_M }) {
        this.LegendItem(CommonConstants.COLOR_SUCCESS, '已答')
        this.LegendItem(CommonConstants.COLOR_WARN, '存疑')
        this.LegendItem(CommonConstants.COLOR_TEXT_HINT, '未答')
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding(CommonConstants.SPACE_M)
  }

  @Builder
  LegendItem(color: ResourceColor, label: string) {
    Row({ space: 4 }) {
      Column()
        .width(12)
        .height(12)
        .backgroundColor(color)
        .borderRadius(3)
      Text(label)
        .fontSize(CommonConstants.FONT_CAPTION)
        .fontColor(CommonConstants.COLOR_TEXT_SUB)
    }
  }

  build() {
    NavDestination() {
      Column() {
        // ========== 顶部标题区 ==========
        Column() {
          // 首行：试卷名（左） + 倒计时胶囊（右）
          // 试卷名在这里是次要信息（作答时看的是题号和倒计时），降到 footnote 13 + 次文本色：
          // 一是把"第 N 题"的层级让出来，二是 13 号下长卷名实测不再被倒计时挤成省略号
          Row() {
            Text(this.viewModel.paperName)
              .fontSize(CommonConstants.FONT_CAPTION)
              .fontColor(CommonConstants.COLOR_TEXT_SUB)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)                               // 占满剩余宽度，超长省略

            // 倒计时文本：服务端时间权威，前端每秒只做视觉递减
            // 版式（iOS 科技风）：警告浅底胶囊 + 时钟符号，替代原来孤零零的一行橙字
            Row({ space: 4 }) {
              SymbolGlyph($r('sys.symbol.clock'))
                .fontSize(14)
                .fontColor([CommonConstants.COLOR_WARN])
              Text(formatCountdown(this.viewModel.remainingSeconds))
                .fontSize(CommonConstants.FONT_CAPTION)
                .fontColor(CommonConstants.COLOR_WARN)
                .fontWeight(FontWeight.Bold)
            }
            .backgroundColor(CommonConstants.COLOR_WARN_SOFT) // 警告浅底
            .borderRadius(CommonConstants.RADIUS_CELL)        // 倒计时胶囊圆角 12（参考项目同值）
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .margin({ left: CommonConstants.SPACE_M })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          // 次行：题号（大） + 已答数（右）
          // iOS 口径：题量信息用 title2，当前题号用主色而不是警告色，橙色只留给倒计时
          Row() {
            Text() {
              Span('第 ')
              Span(`${this.viewModel.currentIndex + 1}`)
                .fontColor(CommonConstants.COLOR_PRIMARY)
                .fontWeight(FontWeight.Bold)
              Span(' 题 / 共 ')
              Span(`${this.viewModel.questions.length}`)
                .fontColor(CommonConstants.COLOR_TEXT_SUB)
              Span(' 题')
            }
            .fontSize(CommonConstants.FONT_SUBTITLE)
            .fontColor(CommonConstants.COLOR_TEXT_SUB)

            Blank()

            // 已答数来自 ViewModel 的既有派生方法，这里只取值展示
            Text(`已答 ${this.viewModel.getAnsweredCount()}`)
              .fontSize(CommonConstants.FONT_CAPTION)
              .fontColor(CommonConstants.COLOR_TEXT_HINT)
          }
          .width('100%')
          .alignItems(VerticalAlign.Bottom)
          .margin({ top: CommonConstants.SPACE_M })

          // 进度条：整卷装载后才出现（value/total 全是 ViewModel 已有状态，纯展示）
          // 轨道用科技青浅底而不是中性灰：与蓝色进度填充同冷色相，读起来是"一条进度"而不是"一条灰杠"
          if (this.viewModel.questions.length > 0) {
            Progress({
              value: this.viewModel.currentIndex + 1,
              total: this.viewModel.questions.length,
              type: ProgressType.Linear
            })
              .color(CommonConstants.COLOR_PRIMARY)
              .backgroundColor(CommonConstants.COLOR_CYAN_SOFT)
              .width('100%')
              .height(6)
              .margin({ top: CommonConstants.SPACE_M })
          }
        }
        .width('100%')
        .padding(CommonConstants.SPACE_M)

        // ========== 中部题目区域 ==========
        // 题干与选项可纵向滚动：长题/大字号下内容不被底部按钮区挤掉
        Scroll(this.questionScroller) {
          Column() {
            if (this.viewModel.questions.length === 0) {
              // 开考请求进行中：整卷尚未装载
              Column() {
                LoadingProgress()
                  .width(40)
                  .height(40)
                Text(this.viewModel.errorMessage !== '' ? this.viewModel.errorMessage : '正在开考...')
                  .fontSize(CommonConstants.FONT_CAPTION)
                  .fontColor(CommonConstants.COLOR_TEXT_SUB)
                  .margin({ top: CommonConstants.SPACE_M })
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
            } else {
              // 题干卡（iOS 分组卡口径）：题型/分值 chip 与题干装进一张白卡，选项留在卡外——
              // 读题区与作答区在版式上分成两层，不再是一路平铺到屏幕底
              Column() {
                // 题型标签 + 分值标签（换算逻辑在 ViewModel；版式改为浅底填充，不再描边）
                Row({ space: 8 }) {
                  Text(this.viewModel.getTypeLabel(this.viewModel.questions[this.viewModel.currentIndex].type))
                    .fontSize(CommonConstants.FONT_CAPTION)
                    .fontColor(CommonConstants.COLOR_PRIMARY)
                    .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT)  // 主色浅底
                    .borderRadius(CommonConstants.RADIUS_CHIP)
                    .padding({ left: 10, right: 10, top: 3, bottom: 3 })

                  // 分值 chip 换靛色浅底：与题型 chip 拉开一档，两个标签不再同色挤在一起
                  Text(`${this.viewModel.questions[this.viewModel.currentIndex].score} 分`)
                    .fontSize(CommonConstants.FONT_CAPTION)
                    .fontColor(CommonConstants.COLOR_ACCENT_INDIGO)
                    .backgroundColor(CommonConstants.COLOR_INDIGO_SOFT)     // 靛色浅底
                    .borderRadius(CommonConstants.RADIUS_CHIP)
                    .padding({ left: 10, right: 10, top: 3, bottom: 3 })
                }
                .alignItems(VerticalAlign.Center)

                // 题干内容
                Text(this.viewModel.questions[this.viewModel.currentIndex].content)
                  .fontSize(CommonConstants.FONT_BODY + this.font.fontSize)
                  .fontColor(CommonConstants.COLOR_TEXT_MAIN)
                  .lineHeight(24)
                  .margin({ top: CommonConstants.SPACE_M })
                  .width('100%')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding(CommonConstants.SPACE_M)
              .backgroundColor(CommonConstants.COLOR_BG_CARD)
              .borderRadius(CommonConstants.RADIUS_CARD)
              .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })

              // 选项列表：单选/判断渲染 Radio，多选渲染 Checkbox；
              // 选中态与点选语义统一由 ViewModel 的 answers 事实源派生
              ForEach(this.viewModel.questions[this.viewModel.currentIndex].options, (option: OptionItem) => {
                Row() {
                  if (this.viewModel.isCurrentMulti()) {
                    Checkbox()
                      .select(this.viewModel.isChecked(option.label))
                      .onChange((isChecked: boolean) => {
                        // 事件只转发：toggle 语义与实时保存由 ViewModel 处理
                        this.viewModel.selectOption(option.label)
                      })
                  } else {
                    Radio({ value: option.label, group: `q_${this.viewModel.currentIndex}` })
                      .checked(this.viewModel.isChecked(option.label))
                      .onChange((isChecked: boolean) => {
                        if (isChecked) {
                          // 事件只转发：替换语义与实时保存由 ViewModel 处理
                          this.viewModel.selectOption(option.label)
                        }
                      })
                  }
                  // 占满剩余宽度：长选项自动换行，不再被屏幕右缘裁掉
                  Text(`${option.label}. ${option.content}`)
                    .fontSize(CommonConstants.FONT_BODY + this.font.fontSize)
                    .fontColor(CommonConstants.COLOR_TEXT_MAIN)
                    .lineHeight(24)
                    .wordBreak(WordBreak.BREAK_WORD)
                    .layoutWeight(1)
                    .margin({ left: 8 })
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)
                .margin({ top: CommonConstants.SPACE_M })
                // 选项卡（参考 OptionRow）：未选=白底 + 1vp 分隔线；选中=主色浅底 + 1.5vp 主色描边
                // 选中与否仍只问 ViewModel（isChecked），View 不加判断
                .backgroundColor(this.viewModel.isChecked(option.label)
                  ? CommonConstants.COLOR_PRIMARY_SOFT : CommonConstants.COLOR_BG_CARD)
                .borderWidth(this.viewModel.isChecked(option.label) ? 1.5 : 1)
                .borderColor(this.viewModel.isChecked(option.label)
                  ? CommonConstants.COLOR_PRIMARY : CommonConstants.COLOR_DIVIDER)
                .borderRadius(CommonConstants.RADIUS_FIELD)
                .padding(CommonConstants.SPACE_M)
              }, (option: OptionItem) => `${this.viewModel.currentIndex}_${option.label}`)
            }
          }
          .width('100%')
          .padding(CommonConstants.SPACE_M)
        }
        .width('100%')
        .layoutWeight(1)
        // Scroll 默认居中放置内容；题目区要求从顶部开始排版
        .align(Alignment.Top)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

        // ========== 底部操作区 ==========
        Column() {
          // 四等分按钮行：Button 自带的水平内边距在窄列里会把"标记存疑"挤成"标记…"，
          // 这里显式把内边距收到 2vp，四行标签都能整词显示（文案本身一个字没改）
          Row({ space: CommonConstants.SPACE_M }) {
            Button('上一题')
              .type(ButtonType.Capsule)
              .layoutWeight(1)
              .padding({ left: 2, right: 2 })
              .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)
              .fontSize(CommonConstants.FONT_CAPTION)
              .enabled(this.viewModel.currentIndex > 0)
              .onClick(() => {
                // 事件只转发：边界保护在 ViewModel
                this.viewModel.prevQuestion()
                this.questionScroller.scrollEdge(Edge.Top)
              })

            Button('下一题')
              .type(ButtonType.Capsule)
              .layoutWeight(1)
              .padding({ left: 2, right: 2 })
              .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)
              .fontSize(CommonConstants.FONT_CAPTION)
              .enabled(this.viewModel.currentIndex < this.viewModel.questions.length - 1)
              .onClick(() => {
                // 事件只转发：边界保护在 ViewModel
                this.viewModel.nextQuestion()
                this.questionScroller.scrollEdge(Edge.Top)
              })

            // 标记存疑：已存疑时按钮换文案与强调色（状态由 ViewModel 判定）
            // 未存疑给警告色浅底（而不是和导航按钮同款灰底）：这一行里它是唯一的"状态动作"，
            // 该和上一题/下一题/答题卡这三个纯导航按钮分开权重
            Button(this.viewModel.isCurrentFlagged() ? '已存疑' : '标记存疑')
              .type(ButtonType.Capsule)
              .layoutWeight(1)
              .padding({ left: 2, right: 2 })
              .backgroundColor(this.viewModel.isCurrentFlagged()
                ? CommonConstants.COLOR_WARN : CommonConstants.COLOR_WARN_SOFT)
              .fontColor(this.viewModel.isCurrentFlagged() ? $r('app.color.text_on_primary') : CommonConstants.COLOR_WARN)
              .fontSize(CommonConstants.FONT_CAPTION)
              .onClick(() => {
                // 事件只转发：状态翻转与上报在 ViewModel
                this.viewModel.toggleFlag()
              })

            Button('答题卡')
              .type(ButtonType.Capsule)
              .layoutWeight(1)
              .padding({ left: 2, right: 2 })
              .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)
              .fontSize(CommonConstants.FONT_CAPTION)
              .onClick(() => {
                this.showCard = true
              })
          }
          .width('100%')

          // 主行动按钮：iOS 科技风 = 蓝→靛对角渐变胶囊 + 冷色辉光
          Button('提交试卷')
            .width('100%')
            .height(CommonConstants.BTN_HEIGHT)
            .borderRadius(CommonConstants.RADIUS_PILL)
            .fontSize(CommonConstants.FONT_BODY)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_on_primary'))
            .linearGradient({
              angle: 135,
              colors: [[CommonConstants.GRADIENT_START, 0], [CommonConstants.GRADIENT_END, 1]]
            })
            .shadow({ radius: 16, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 6 })
            .margin({ top: CommonConstants.SPACE_M })
            .enabled(this.viewModel.questions.length > 0)
            .onClick(() => {
              // 事件只转发：交卷与闸门在 ViewModel；跳转由 finishedAttemptId 信号驱动
              this.viewModel.submit('MANUAL')
            })
        }
        .width('100%')
        .padding(CommonConstants.SPACE_M)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(CommonConstants.COLOR_BG_PAGE)
      // 答题卡半模态面板
      .bindSheet($$this.showCard, this.AnswerCardSheet(), {
        height: SheetSize.MEDIUM,
        dragBar: true,
        showClose: true
      })
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      // onReady 每次导航进入只触发一次：取路由参数（paperId）开考/续考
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
