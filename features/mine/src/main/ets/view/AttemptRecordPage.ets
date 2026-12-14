// 考试记录页（View 层，mine 域内路由页面）— 实训 8-4 协作卡 B，按设计稿 P11 手机 sm 还原
//
// 【只换外观、不动逻辑】
//   零业务判断不变：记录数据、交卷方式文案全部来自 AttemptRecordViewModel；
//   触底加载只转发事件（哨兵 onAppear → loadMore），分页规则仍在 ViewModel；
//   onReady 里 loadFirstPage 的加载时机不变；返回沿用系统 pop（改为 TitleBar 触发同一栈操作）。
//   元素一律使用 common 组件：TitleBar（返回态）、RecordRow、EmptyState。
//   实训 8-5 卡C：md / lg（分栏右栏）不显示返回标题栏，改大标题（20 Bold）+ 统计（14 次要色）；
//   页边距 pick(16,24,32)。sm 外观与 8-4 完全一致；断点只读。
import { TitleBar, RecordRow, EmptyState, EmptyKind, Typography,
  BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { formatDuration } from '@zhititong/common'
import { AttemptRecord } from '@zhititong/common'
import { AttemptRecordViewModel } from '../viewModel/AttemptRecordViewModel'

@ComponentV2
export struct AttemptRecordPage {
  @Local viewModel: AttemptRecordViewModel = new AttemptRecordViewModel()

  // 断点（只读）：sm 栈式带返回标题栏，md / lg 处于分栏右栏改大标题
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // onReady 拿到的路由上下文：TitleBar 返回用它的栈 pop，等价于原系统标题栏返回
  private navCtx: NavDestinationContext | undefined = undefined

  private isSplit(): boolean {
    return this.bp.current !== Breakpoints.SM
  }

  build() {
    NavDestination() {
      Column() {
        // ===== 顶部：分栏右栏无返回，大标题 + 统计；栈式仍返回态 TitleBar =====
        if (this.isSplit()) {
          Column({ space: 2 }) {
            Text('考试记录')
              .fontSize(Typography.TITLE_1)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(`共 ${this.viewModel.total} 次考试`)
              .fontSize(Typography.BODY_SMALL)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding({ left: this.bp.pick(16, 24, 32), right: this.bp.pick(16, 24, 32), top: 12, bottom: 8 })
        } else {
          TitleBar({
            title: '考试记录',
            showBack: true,
            onBack: () => {
              this.navCtx?.pathStack.pop()
            }
          })
        }

        if (this.viewModel.records.length === 0 && this.viewModel.errorMessage !== '') {
          // ===== 加载失败：EmptyState LOAD_FAILED，重试调页面原来的加载方法 =====
          Column() {
            EmptyState({
              kind: EmptyKind.LOAD_FAILED,
              onRetry: () => {
                this.viewModel.loadFirstPage()
              }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.records.length === 0) {
          // ===== 空态 / 加载中 =====
          Column() {
            EmptyState({
              kind: this.viewModel.loading ? EmptyKind.LOADING : EmptyKind.NO_RECORD,
              message: this.viewModel.loading ? '' : '还没有考试记录，去刷一套题吧'
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          // ===== 记录列表（触底加载下一页） =====
          if (!this.isSplit()) {
            Text(`共 ${this.viewModel.total} 次考试`)
              .fontSize(Typography.scaled(Typography.BODY_SMALL, 0))
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
              .padding({ left: 16, right: 16, top: 4 })
          }

          List({ space: 12 }) {
            ForEach(this.viewModel.records, (record: AttemptRecord) => {
              ListItem() {
                RecordRow({
                  title: record.paperName,
                  timeText: record.startTime,
                  submitTypeText: this.viewModel.getSubmitTypeText(record),
                  score: record.score,
                  usedTimeText: formatDuration(record.usedTime),
                  passed: record.passed
                })
              }
            }, (record: AttemptRecord) => record.id)

            // 底部哨兵：触底即加载下一页；到底后给出提示（写法沿用原页面）
            ListItem() {
              Row() {
                Text(this.viewModel.hasMore ? '加载中...' : `已全部加载（共 ${this.viewModel.total} 条）`)
                  .fontSize(Typography.CAPTION)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')
              .height(48)
              .justifyContent(FlexAlign.Center)
              .onAppear(() => {
                // 事件只转发：是否真的请求由 ViewModel 的 hasMore 决定
                this.viewModel.loadMore()
              })
            }
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .padding({ left: this.bp.pick(16, 24, 32), right: this.bp.pick(16, 24, 32), top: 12, bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .hideTitleBar(true)
    .linearGradient({
      angle: 180,
      colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
    })
    .onReady((ctx: NavDestinationContext) => {
      this.navCtx = ctx
      this.viewModel.loadFirstPage()
    })
  }
}
// 系统路由表入口：RouteConstants.ATTEMPT_RECORD
// route_map.json 的 buildFunction 指向这里，跳转方只认路由名，不需要 import 本页面
@Builder
export function AttemptRecordPageBuilder() {
  AttemptRecordPage()
}
