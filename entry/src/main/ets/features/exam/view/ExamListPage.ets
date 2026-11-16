/**
 * ExamListPage — 考卷列表页（Exam 域内路由页面，View 层）
 *
 * 【作用】
 *   接收科目页传入的 categoryName，展示该科目下过滤后的考卷列表；
 *   点击任意考卷行 → 通过根栈 pageStack 打开沉浸式答题页（盖住底部 Tab）。
 *
 * 【分层职责（View 层）】
 *   零业务判断：科目名与考卷列表数据全部来自 ExamListViewModel；
 *   导航职责留在本层：onReady 从路由参数取科目名后交给 ViewModel；
 *   状态持有：用 @Local 持有 viewModel 实例，@Trace 字段变更自动刷新 UI。
 *
 * 【关键概念】
 *   NavDestination         : 导航目标页根容器（页面根节点）
 *   onReady                : 在子组件构建前触发，用于从 NavDestinationContext 取路由参数
 *   pathInfo.param         : 上游 pushPathByName(name, param) 传入的参数
 *   @Local                 : 页面内部状态（此处持有 ViewModel 实例）
 *   @Consumer('pageStack') : 跨层级直取根栈，用于沉浸式跳转
 *   List/ListItem          : 列表容器与列表项
 *   ForEach                : 循环渲染，key 用全局唯一的 paper.id
 */
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { PaperInfo } from '@zhititong/common'
import { ExamListViewModel } from '../viewModel/ExamListViewModel'

// ===== 考卷行子组件 =====
// 作用：展示一张考卷的完整信息（名称、等级标签、题量/时长/及格分、已考次数、成绩）
// 版式（iOS 科技风）：白卡与投影由 List 容器统一给，行内只有内容 + 底部发丝分隔线（最后一行不画）
@ComponentV2
struct ExamPaperRow {
  @Param @Require paper: PaperInfo
  // 是否分组列表最后一行：只决定要不要画发丝线，纯视觉、不涉及业务
  @Param @Require isLastRow: boolean
  // 沉浸式详情：跨层级直取根栈，push 后盖住底部 Tab（与首页 PaperCard 一致）
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  build() {
    Column() {
      Row() {
        // ===== 最左：图标块 =====
        Column() {
          SymbolGlyph($r('sys.symbol.doc_text'))
            .fontSize(22)
            .fontColor([CommonConstants.COLOR_PRIMARY])
        }
        .width(44)
        .height(44)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT)  // 主色浅底
        .borderRadius(CommonConstants.RADIUS_CELL)            // 内嵌小块圆角 12
        .margin({ right: CommonConstants.SPACE_M })

        // ===== 中间：试卷信息 =====
        Column({ space: 6 }) {
          // 第一行：试卷名
          // 与首页同理：长卷名单行必然截断，放开到两行折行 + 固定行高
          Text(this.paper.paperName)
            .fontSize(CommonConstants.FONT_BODY)              // 字号 16 = iOS body
            .fontWeight(FontWeight.Medium)                     // iOS 列表行标题用中等字重
            .fontColor(CommonConstants.COLOR_TEXT_MAIN)        // 主文本色
            .lineHeight(22)                                    // 两行时行距稳定
            .maxLines(2)                                       // 最多两行，不再一行截断
            .wordBreak(WordBreak.BREAK_WORD)                   // 按词断行，避免中文被硬切
            .width('100%')

          // 第二行：等级标签（浅底填充，不再描边）+ 科目名
          Row({ space: 8 }) {
            Text(this.paper.levelName)
              .fontSize(CommonConstants.FONT_CAPTION)            // 字号 13 = iOS footnote
              .fontColor(CommonConstants.COLOR_PRIMARY)          // 主色
              .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT) // 浅底
              .borderRadius(CommonConstants.RADIUS_CHIP)         // 标签圆角 8
              .padding({ left: 8, right: 8, top: 2, bottom: 2 }) // 标签内边距

            Text(this.paper.categoryName)
              .fontSize(CommonConstants.FONT_CAPTION)
              .fontColor(CommonConstants.COLOR_TEXT_HINT)        // 提示灰
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          // 第三行：题量 · 时长 · 及格分
          Text(`共 ${this.paper.questionCount} 题 · ${this.paper.duration} 分钟 · 及格 ${this.paper.passScore} 分`)
            .fontSize(CommonConstants.FONT_CAPTION)              // 字号 13
            .fontColor(CommonConstants.COLOR_TEXT_SUB)           // 次文本色

          // 第四行：已考次数（契约语义：maxAttempts 为 0 是"不限次数"的哨兵值，不能原样渲染成 "已考 2/0 次"）
          if (this.paper.maxAttempts > 0) {
            Text(`已考 ${this.paper.attemptCount}/${this.paper.maxAttempts} 次`)
              .fontSize(CommonConstants.FONT_CAPTION)
              .fontColor(CommonConstants.COLOR_TEXT_HINT)
          } else {
            Text(`已考 ${this.paper.attemptCount} 次 · 不限次数`)
              .fontSize(CommonConstants.FONT_CAPTION)
              .fontColor(CommonConstants.COLOR_TEXT_HINT)
          }
        }
        .layoutWeight(1)                                        // 中间列占满剩余空间
        .alignItems(HorizontalAlign.Start)                      // 左对齐

        // ===== 右侧：成绩徽章（条件渲染：考过显示最好成绩，否则显示"未考"） =====
        if (this.paper.bestScore > 0) {
          Text(`最好 ${this.paper.bestScore} 分`)
            .fontSize(CommonConstants.FONT_CAPTION)
            .fontColor(CommonConstants.COLOR_SUCCESS)          // 成功绿
            .backgroundColor(CommonConstants.COLOR_SUCCESS_SOFT) // 成功浅底
            .borderRadius(CommonConstants.RADIUS_CHIP)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        } else {
          Text('未考')
            .fontSize(CommonConstants.FONT_CAPTION)
            .fontColor(CommonConstants.COLOR_TEXT_HINT)        // 提示灰
            .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)  // 中性浅底
            .borderRadius(CommonConstants.RADIUS_CHIP)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        }
      }
      .width('100%')
      .padding(CommonConstants.SPACE_M)                        // 行内边距 16
      .alignItems(VerticalAlign.Center)                        // iOS 列表行：内容垂直居中
      .onClick(() => {
        // 沉浸式详情：push 到根栈，盖住底部 Tab
        this.pageStack.pushPathByName(RouteConstants.EXAM_DETAIL, this.paper.id)
      })

      // ===== 发丝分隔线：左端缩进到文字起笔处（行内边距 16 + 图标 44 = 60）=====
      if (!this.isLastRow) {
        Divider()
          .color(CommonConstants.COLOR_HAIRLINE)               // 发丝线
          .strokeWidth(1)
          .margin({ left: 60 })
      }
    }
    .width('100%')
  }
}

// ===== 考卷列表页主组件（导出给 ExamRouter 使用）=====
@ComponentV2
export struct ExamListPage {
  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: ExamListViewModel = new ExamListViewModel()

  build() {
    NavDestination() {
      if (this.viewModel.papers.length === 0) {
        // ===== 空态：该科目下没有考卷 =====
        Column() {
          Text('该科目暂无考卷')
            .fontSize(CommonConstants.FONT_BODY)
            .fontColor(CommonConstants.COLOR_TEXT_HINT)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        // ===== 考卷列表（iOS 分组列表：一张白卡装下所有行，卡片高度跟着内容走，不留白尾）=====
        // 容器由 List 换成 Scroll + Column：List 会强制填满父容器剩余高度，
        // 两张考卷下面就会拖出一大片空白；Scroll 里的 Column 只占内容高度，长列表照样能滚。
        Scroll() {
          Column() {
            ForEach(this.viewModel.papers, (paper: PaperInfo, index: number) => {
              ExamPaperRow({
                paper: paper,                                  // 向行组件传入 paper
                isLastRow: index === this.viewModel.papers.length - 1
              })
            }, (paper: PaperInfo) => paper.id)                 // key 用全局唯一的 paper.id
          }
          .width('100%')
          .backgroundColor(CommonConstants.COLOR_BG_CARD)      // 分组卡白底
          .borderRadius(CommonConstants.RADIUS_CARD)           // 圆角 16
          .clip(true)                                          // 圆角裁掉首末行溢出
          .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
        }
        .width('100%')
        .layoutWeight(1)                                       // 占满标题栏以下的空间
        .padding(CommonConstants.SPACE_M)                      // 卡片四周留白 16
        .align(Alignment.Top)                                  // 卡片靠顶，不被 Scroll 垂直居中
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .title(this.viewModel.categoryName)                      // 标题栏显示科目名
    .backgroundColor(CommonConstants.COLOR_BG_PAGE)          // 页面背景（iOS grouped）
    .onReady((context: NavDestinationContext) => {
      // 导航职责留在 View 层：onReady 在子组件构建前取参数，避免先闪空态再出列表
      // SDK 中 NavPathInfo.param 声明为 unknown（ArkTS 禁止 unknown 类型），故按契约强转为 string
      const param = context.pathInfo?.param as string
      // 业务交给 ViewModel：按科目过滤试卷（过滤逻辑下沉为 PaperUtils 可测纯函数）
      this.viewModel.loadByCategory(param === undefined ? '' : param)
    })
  }
}
