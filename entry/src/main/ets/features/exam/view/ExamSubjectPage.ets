/**
 * ExamSubjectPage — 考试科目页组件（View 层）— 实训 8-4 协作卡 C，按设计稿 P04 手机 sm 还原
 *
 * 【只换外观、不动逻辑】
 *   零业务判断不变：科目分组数据全部来自 SubjectViewModel；aboutToAppear → loadCategories 不变；
 *   域根结构原样保留：Navigation(examStack) 自持子栈 + ExamRouter 域内路由注册；
 *   点击卡片 → push 考卷列表的跳转逻辑从 ExamSubjectCard 移入本页（目标栈、路由名、参数不变）。
 *   元素一律使用 common 组件：TitleBar（大标题态 showBack:false）、SubjectTile。
 *   ExamSubjectCard.ets 不再引用（不删除）。
 */
import { RouteConstants, CategoryGroup, TitleBar, SubjectTile, Typography } from '@zhititong/common'
import { ExamListPage } from './ExamListPage'
import { SubjectViewModel } from '../viewModel/SubjectViewModel'

// ===== 考试科目页主组件（导出给外部使用）=====
@ComponentV2
export struct ExamSubjectPage {
  // 三级导航：Exam 域自持子栈
  @Provider('examStack') examStack: NavPathStack = new NavPathStack()

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: SubjectViewModel = new SubjectViewModel()

  // 进入页面时触发首屏数据加载（View 只负责触发，业务在 ViewModel 内完成）
  aboutToAppear(): void {
    this.viewModel.loadCategories()
  }

  /**
   * 科目图标映射（协作卡 C 要求，写在页面私有方法）：
   * HarmonyOS→subject_01、ArkTS 语言→subject_02、ArkUI 界面开发→subject_03、
   * Stage 模型→subject_04、网络与数据→subject_05，其余→subject_01
   */
  private subjectIcon(name: string): ResourceStr {
    if (name === 'ArkTS 语言') {
      return $r('app.media.subject_02')
    }
    if (name === 'ArkUI 界面开发') {
      return $r('app.media.subject_03')
    }
    if (name === 'Stage 模型') {
      return $r('app.media.subject_04')
    }
    if (name === '网络与数据') {
      return $r('app.media.subject_05')
    }
    return $r('app.media.subject_01')
  }

  // Exam 域内路由注册
  @Builder
  ExamRouter(name: string, param: Object) {
    if (name === RouteConstants.EXAM_LIST) {
      ExamListPage()
    }
  }

  build() {
    Navigation(this.examStack) {
      Column() {
        // ===== 顶部：大标题态 TitleBar（无返回）+ 副标题（按 P04 画板文案） =====
        TitleBar({ title: '刷题', showBack: false })

        Text('选择认证科目，进入后挑一套试卷开始模拟')
          .fontSize(Typography.BODY_SMALL)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .padding({ left: 16, right: 16 })
          .margin({ top: 4, bottom: 16 })

        // ===== 科目网格：两列等宽，格子用 SubjectTile =====
        Grid() {
          ForEach(this.viewModel.categories, (group: CategoryGroup) => {
            GridItem() {
              SubjectTile({
                name: group.categoryName,
                paperCount: group.count,
                icon: this.subjectIcon(group.categoryName),
                onTap: () => {
                  // 域内跳转：push 到 examStack，底部 Tab 仍然可见（原 ExamSubjectCard 逻辑移入）
                  this.examStack.pushPathByName(RouteConstants.EXAM_LIST, group.categoryName)
                }
              })
            }
          }, (group: CategoryGroup) => group.categoryName)
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(12)
        .columnsGap(12)
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .padding({ left: 16, right: 16, bottom: 16 })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .backgroundColor($r('app.color.bg_page'))
    }
    .navDestination(this.ExamRouter)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}
