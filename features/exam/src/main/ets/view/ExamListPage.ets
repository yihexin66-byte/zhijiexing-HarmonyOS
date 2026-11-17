/**
 * ExamListPage — 考卷列表页（Exam 域内路由页面，View 层）— 实训 8-4 协作卡 C，按设计稿 P05 手机 sm 还原
 *
 * 【只换外观、不动逻辑】
 *   零业务判断不变：科目名与考卷列表数据全部来自 ExamListViewModel；
 *   onReady 从路由参数取科目名交给 ViewModel 的写法不变；
 *   点击考卷行 → 根栈 pageStack push 沉浸式答题页：跳转逻辑从行内子组件 ExamPaperRow 移入本页，
 *   目标栈（@Consumer('pageStack')）、路由名（EXAM_DETAIL）与参数（paper.id）不变；
 *   maxAttempts=0 是"不限次数"哨兵值的契约处理保留在 attemptText 文案里。
 *   元素一律使用 common 组件：TitleBar（返回态）、PaperListRow、EmptyState（NO_PAPER）。
 *   实训 8-5：右栏感知分栏——md / lg（分栏右栏）不显示返回标题栏，改大标题 + 统计副题；
 *   考卷列表 lg 两列（List.lanes）；间距用 bp.pick。sm 外观与 8-4 完全一致。
 *   旧行组件 ExamPaperRow（本文件内联）不再保留；ExamSubjectCard.ets 不再引用不删除。
 */
import {
  RouteConstants,
  PaperInfo,
  TitleBar,
  PaperListRow,
  EmptyState,
  EmptyKind,
  Typography,
  BreakpointState,
  BreakpointSystem,
  Breakpoints
} from '@zhititong/common'
import { ExamListViewModel } from '../viewModel/ExamListViewModel'

// ===== 考卷列表页主组件（导出给 ExamRouter 使用）=====
@ComponentV2
export struct ExamListPage {
  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: ExamListViewModel = new ExamListViewModel()

  // 断点（只读）：sm 栈式带返回标题栏，md / lg 处于分栏右栏改大标题
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // 沉浸式详情：跨层级直取根栈，push 后盖住底部 Tab（原行组件的写法移到页面层）
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // onReady 拿到的路由上下文：TitleBar 返回用它的栈 pop，等价于原系统标题栏返回
  private navCtx: NavDestinationContext | undefined = undefined

  private isSplit(): boolean {
    return this.bp.current !== Breakpoints.SM
  }

  /**
   * 已考次数文案（契约语义：maxAttempts 为 0 是"不限次数"的哨兵值，不能原样渲染成 "已考 2/0 次"）
   */
  private attemptText(paper: PaperInfo): string {
    if (paper.maxAttempts > 0) {
      return `已考 ${paper.attemptCount}/${paper.maxAttempts} 次`
    }
    return '不限次数'
  }

  build() {
    NavDestination() {
      Column() {
        // ===== 顶部：分栏右栏无返回，改大标题；栈式仍是返回态 TitleBar（标题为科目名） =====
        if (this.isSplit()) {
          Column({ space: 2 }) {
            Text(this.viewModel.categoryName)
              .fontSize(Typography.TITLE_1)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(`共 ${this.viewModel.papers.length} 套试卷`)
              .fontSize(Typography.BODY_SMALL)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding({ left: this.bp.pick(16, 16, 20), right: this.bp.pick(16, 16, 20), top: 12, bottom: 8 })
        } else {
          TitleBar({
            title: this.viewModel.categoryName,
            showBack: true,
            onBack: () => {
              this.navCtx?.pathStack.pop()
            }
          })
        }

        if (this.viewModel.papers.length === 0) {
          // ===== 空态：该科目下没有考卷 =====
          Column() {
            EmptyState({ kind: EmptyKind.NO_PAPER })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          // ===== 考卷列表 =====
          if (!this.isSplit()) {
            Text(`共 ${this.viewModel.papers.length} 套试卷`)
              .fontSize(Typography.BODY_SMALL)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
              .padding({ left: 16, right: 16, top: 4 })
          }

          List({ space: this.bp.pick(12, 12, 16) }) {
            ForEach(this.viewModel.papers, (paper: PaperInfo) => {
              ListItem() {
                PaperListRow({
                  title: paper.paperName,
                  levelText: paper.levelName,
                  questionCount: paper.questionCount,
                  durationMinutes: paper.duration,
                  passScore: paper.passScore,
                  attemptText: this.attemptText(paper),
                  bestScore: paper.bestScore > 0 ? paper.bestScore : -1,
                  onTap: () => {
                    // 沉浸式详情：push 到根栈，盖住底部 Tab（与原行组件完全一致）
                    this.pageStack.pushPathByName(RouteConstants.EXAM_DETAIL, paper.id)
                  }
                })
              }
            }, (paper: PaperInfo) => paper.id)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          // 一多写法①：lg 考卷两列（lanes），间距随断点 pick；sm 与 8-4 一致（1 列、space 12、边距 16）
          .lanes(this.bp.pick(1, 1, 2), 16)
          .padding({ left: this.bp.pick(16, 16, 20), right: this.bp.pick(16, 16, 20), top: 12, bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.bg_page'))
    .onReady((context: NavDestinationContext) => {
      this.navCtx = context
      // 导航职责留在 View 层：onReady 在子组件构建前取参数，避免先闪空态再出列表
      // SDK 中 NavPathInfo.param 声明为 unknown（ArkTS 禁止 unknown 类型），故按契约强转为 string
      const param = context.pathInfo?.param as string
      // 业务交给 ViewModel：按科目过滤试卷（过滤逻辑下沉为 PaperUtils 可测纯函数）
      this.viewModel.loadByCategory(param === undefined ? '' : param)
    })
  }
}
// 系统路由表入口：RouteConstants.ExamList
// route_map.json 的 buildFunction 指向这里，跳转方只认路由名，不需要 import 本页面
@Builder
export function ExamListPageBuilder() {
  ExamListPage()
}
