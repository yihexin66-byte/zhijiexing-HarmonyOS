/**
 * ExamSubjectPage — 考试科目页组件（View 层）— 实训 8-4 按 P04 手机 sm 还原；实训 8-5 精讲"刷题分栏"
 *
 * 【只换布局、不动逻辑】
 *   零业务判断不变：科目分组数据全部来自 SubjectViewModel；aboutToAppear → loadCategories 不变；
 *   域根结构原样保留：Navigation(examStack) 自持子栈 + ExamRouter 域内路由注册；
 *   断点只读：@Local bp = BreakpointSystem.getState()，不自行监听窗口尺寸；
 *   三种约定写法：①左栏内边距用 bp.pick；②Navigation.mode sm 栈式 / md+lg 分栏；
 *   ③结构不同用 if 切 @Builder（sm 两列网格 / 大屏科目列表）；
 *   分栏时打开科目用 replacePathByName 原地替换右栏（右栏永远只有一页），栈式仍 pushPathByName（可返回）；
 *   sm 外观与 8-4 完全一致（subjectGrid 分支数值未动）。
 *   ExamSubjectCard.ets 不再引用（不删除）。
 */
import {
  RouteConstants,
  CategoryGroup,
  Typography,
  TitleBar,
  SubjectTile,
  BreakpointState,
  BreakpointSystem,
  Breakpoints
} from '@zhititong/common'
import { SubjectViewModel } from '../viewModel/SubjectViewModel'
import { ExamListPage } from './ExamListPage'

// ===== 考试科目页主组件（导出给外部使用）=====
@ComponentV2
export struct ExamSubjectPage {
  // 三级导航：Exam 域自持子栈
  @Provider('examStack') examStack: NavPathStack = new NavPathStack()

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: SubjectViewModel = new SubjectViewModel()

  // 断点（只读）：sm 栈式，md / lg 分栏
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // 分栏时左栏高亮的科目（即右栏正在显示的科目）
  @Local selectedName: string = ''

  // 进入页面时触发首屏数据加载（View 只负责触发，业务在 ViewModel 内完成）
  aboutToAppear(): void {
    this.viewModel.loadCategories()
  }

  // 科目加载完成、或从 sm 切到 md / lg 时：右栏不能空着，默认显示第一个科目
  @Monitor('viewModel.categories', 'bp.current')
  onLayoutChanged(): void {
    this.ensureDetail()
  }

  private isSplit(): boolean {
    return this.bp.current !== Breakpoints.SM
  }

  private ensureDetail(): void {
    if (!this.isSplit() || this.viewModel.categories.length === 0) {
      return
    }
    if (this.selectedName === '') {
      this.selectedName = this.viewModel.categories[0].categoryName
    }
    if (this.examStack.size() === 0) {
      this.examStack.pushPathByName(RouteConstants.EXAM_LIST, this.selectedName)
    }
  }

  // 打开科目：分栏时右栏原地替换（不叠页），栈式时压栈（可返回）
  private openSubject(name: string): void {
    this.selectedName = name
    if (this.isSplit()) {
      this.examStack.replacePathByName(RouteConstants.EXAM_LIST, name)
    } else {
      this.examStack.pushPathByName(RouteConstants.EXAM_LIST, name)
    }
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

  // sm：标题栏 + 两列科目网格（8-4 原样）
  @Builder
  subjectGrid() {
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
                // 域内跳转：栈式压栈，底部 Tab 仍然可见
                this.openSubject(group.categoryName)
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

  // md / lg 左栏的一行科目：配图 + 名称/套数 + 箭头，选中行浅蓝底
  @Builder
  subjectRow(group: CategoryGroup) {
    Row({ space: 12 }) {
      Image(this.subjectIcon(group.categoryName))
        .width(40)
        .height(40)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)
      Column({ space: 2 }) {
        Text(group.categoryName)
          .fontSize(Typography.BODY)
          .fontWeight(FontWeight.Medium)
          .fontColor(group.categoryName === this.selectedName
            ? $r('app.color.brand_primary') : $r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`共 ${group.count} 套`)
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.text_secondary'))
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      Image($r('app.media.ic_right'))
        .width(18)
        .height(18)
        .fillColor(group.categoryName === this.selectedName
          ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding(12)
    .borderRadius($r('app.float.radius_md'))
    .backgroundColor(group.categoryName === this.selectedName
      ? $r('app.color.brand_primary_soft') : $r('app.color.bg_card'))
    .onClick(() => {
      this.openSubject(group.categoryName)
    })
  }

  // md / lg 左栏：大标题 + 副题 + 科目列表
  @Builder
  subjectList() {
    Column({ space: 8 }) {
      Text('刷题')
        .fontSize(Typography.DISPLAY)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .lineHeight(32)
      Text('选择认证科目')
        .fontSize(Typography.BODY_SMALL)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(20)
      List({ space: 8 }) {
        ForEach(this.viewModel.categories, (group: CategoryGroup) => {
          ListItem() {
            this.subjectRow(group)
          }
        }, (group: CategoryGroup) => `${group.categoryName}_${group.categoryName === this.selectedName}`)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({
      left: this.bp.pick(16, 16, 20),
      right: this.bp.pick(16, 16, 20),
      top: this.bp.pick(8, 8, 16),
      bottom: 16
    })
    .backgroundColor($r('app.color.bg_page'))
  }

  build() {
    Navigation(this.examStack) {
      // 结构随断点切换：sm 两列网格 / md lg 左栏科目列表
      if (this.isSplit()) {
        this.subjectList()
      } else {
        this.subjectGrid()
      }
    }
    .navDestination(this.ExamRouter)
    .hideTitleBar(true)
    // 一多核心：同一个 Navigation，sm 栈式（科目页 → 考卷页），md / lg 分栏（左科目、右考卷）
    .mode(this.isSplit() ? NavigationMode.Split : NavigationMode.Stack)
    .navBarWidth(this.bp.pick(280, 280, 320))
  }
}
