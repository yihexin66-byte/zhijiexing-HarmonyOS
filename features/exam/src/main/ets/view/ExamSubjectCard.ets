/**
 * ExamSubjectCard — 科目卡片子组件（View 层）
 *
 * 【作用】
 *   展示一个科目的名称和试卷套数；点击后 push 到 Exam 域内考卷列表页。
 *
 * 【架构位置】
 *   features/exam/view/ 目录 → 可复用子组件独立成文件（文件名与类名一致）。
 *
 * 【分层职责（View 层）】
 *   纯展示 + 事件转发：所有展示数据由 @Param 传入；
 *   导航操作留在 View 层（@Consumer 取 exam 域内子栈）。
 */
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { CategoryGroup } from '@zhititong/common'

@ComponentV2
export struct ExamSubjectCard {
  @Param @Require group: CategoryGroup
  @Consumer('examStack') examStack: NavPathStack = new NavPathStack()

  build() {
    // 版式（iOS 科技风）：网格单元较窄（两列），保持"图标在上、文案在下"的竖排卡片；
    // 卡片是 iOS 分组卡的白底 + 圆角 16 + 冷色辉光，不再描边（发丝线只用在列表行之间）。
    Column({ space: CommonConstants.SPACE_M }) {
      // 图标块：蓝→科技青的对角渐变 + 白符号
      // 首页的文档图标块是"浅底 + 主色符号"，这里改成实底色块，两个入口在视觉上分得开
      Column() {
        SymbolGlyph($r('sys.symbol.book'))
          .fontSize(22)
          .fontColor([CommonConstants.COLOR_TEXT_ON_DARK])
      }
      .width(44)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .linearGradient({
        angle: 135,
        colors: [[CommonConstants.GRADIENT_START, 0], [CommonConstants.COLOR_ACCENT_CYAN, 1]]
      })
      .borderRadius(CommonConstants.RADIUS_CELL)           // 内嵌小块圆角 12

      // 科目名称 + 试卷套数（如"共 5 套"）
      Column({ space: 4 }) {
        Text(this.group.categoryName)
          .fontSize(CommonConstants.FONT_BODY)              // 字号 16 = iOS body
          .fontWeight(FontWeight.Medium)                     // iOS 卡片标题用中等字重
          .fontColor(CommonConstants.COLOR_TEXT_MAIN)        // 主文本色
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(`共 ${this.group.count} 套`)
          .fontSize(CommonConstants.FONT_CAPTION)            // 字号 13 = iOS footnote
          .fontColor(CommonConstants.COLOR_TEXT_SUB)         // 次文本色
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)                     // 左对齐
    }
    .width('100%')
    .backgroundColor(CommonConstants.COLOR_BG_CARD)          // 白底卡片（不再写死白色字面量）
    .borderRadius(CommonConstants.RADIUS_CARD)               // 圆角 16
    .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
    .padding(CommonConstants.SPACE_M)                      // 内边距 16
    .alignItems(HorizontalAlign.Start)                     // 竖排内容左对齐
    .onClick(() => {
      // 域内跳转：push 到 examStack，底部 Tab 仍然可见——对比首页卡片的根栈跳转
      this.examStack.pushPathByName(RouteConstants.EXAM_LIST, this.group.categoryName)
    })
  }
}
