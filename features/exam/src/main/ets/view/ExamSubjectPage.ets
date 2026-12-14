/**
 * ExamSubjectPage — 参考“智解星”题库页重做（第一阶段）
 *
 * 保留：PaperService 全量试卷、下拉加载/错误重试、点击试卷直接进入原有考试详情。
 * 新增：标题、搜索、难度筛选、参考项目试卷卡样式。
 * 科目二级列表路由仍保留在工程中，后续阶段再以“科目筛选”入口接回。
 */
import { RouteConstants, PaperInfo, BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { SubjectViewModel } from '../viewModel/SubjectViewModel'

@ComponentV2
export struct ExamSubjectPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()
  @Local viewModel: SubjectViewModel = new SubjectViewModel()
  @Local bp: BreakpointState = BreakpointSystem.getState()

  aboutToAppear(): void {
    this.viewModel.loadPapers()
  }

  private openPaper(paper: PaperInfo): void {
    this.pageStack.pushPathByName(RouteConstants.EXAM_DETAIL, paper.id)
  }

  private levelText(paper: PaperInfo): string {
    return paper.levelName !== '' ? paper.levelName : paper.categoryName
  }

  private actionText(paper: PaperInfo): string {
    return paper.attemptCount > 0 ? '再练一次' : '开始练习'
  }

  @Builder
  searchBox() {
    Row({ space: 8 }) {
      Image($r('app.media.ic_search'))
        .width(19)
        .height(19)
        .fillColor($r('app.color.text_tertiary'))
      TextInput({ text: this.viewModel.query, placeholder: '搜索试卷名称' })
        .layoutWeight(1)
        .height(46)
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_tertiary'))
        .backgroundColor(Color.Transparent)
        .padding(0)
        .onChange((value: string) => {
          this.viewModel.setQuery(value)
        })
      if (this.viewModel.query.length > 0) {
        Image($r('app.media.ic_xcircle'))
          .width(18)
          .height(18)
          .fillColor($r('app.color.text_tertiary'))
          .onClick(() => {
            this.viewModel.setQuery('')
          })
      }
    }
    .width('100%')
    .height(50)
    .padding({ left: 14, right: 12 })
    .borderRadius(16)
    .backgroundColor($r('app.color.bg_card'))
  }

  @Builder
  levelChip(label: string, active: boolean) {
    Text(label)
      .fontSize(12)
      .fontWeight(active ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(active ? Color.White : $r('app.color.text_secondary'))
      .padding({ left: 15, right: 15, top: 8, bottom: 8 })
      .borderRadius(20)
      .backgroundColor(active ? $r('app.color.brand_primary_pressed') : $r('app.color.bg_card'))
      .onClick(() => {
        this.viewModel.setLevel(active ? '' : label)
      })
  }

  @Builder
  levelsRow() {
    Scroll() {
      Row({ space: 8 }) {
        this.levelChip('全部', this.viewModel.selectedLevel === '')
        ForEach(this.viewModel.levels, (level: string) => {
          this.levelChip(level, this.viewModel.selectedLevel === level)
        }, (level: string) => level)
      }
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
  }

  @Builder
  metaChip(text: string) {
    Text(text)
      .fontSize(10)
      .fontColor($r('app.color.text_secondary'))
      .padding({ left: 7, right: 7, top: 3, bottom: 3 })
      .borderRadius(6)
      .backgroundColor('#F4F7FC')
  }

  @Builder
  paperCard(paper: PaperInfo) {
    Column() {
      Row({ space: 13 }) {
        Column() {
          Image($r('app.media.ic_book'))
            .width(23)
            .height(23)
            .fillColor(Color.White)
        }
        .width(46)
        .height(46)
        .justifyContent(FlexAlign.Center)
        .borderRadius(15)
        .linearGradient({ angle: 135, colors: [['#7FA6FF', 0], ['#3F6FE8', 1]] })

        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(paper.paperName)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
            if (this.levelText(paper) !== '') {
              Text(this.levelText(paper))
                .fontSize(9)
                .fontColor($r('app.color.brand_primary_pressed'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(6)
                .backgroundColor($r('app.color.brand_primary_soft'))
            }
          }
          .width('100%')

          if (paper.categoryName.length > 0) {
            Text(`${paper.categoryName} · ${paper.questionCount} 道练习题`)
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      Row({ space: 6 }) {
        this.metaChip(`${paper.questionCount} 题`)
        this.metaChip(`${paper.duration} 分钟`)
        this.metaChip(`${paper.passScore} 分及格`)
      }
      .width('100%')
      .margin({ top: 10 })

      Divider()
        .strokeWidth(1)
        .color('#CCE9EEF5')
        .margin({ top: 12, bottom: 10 })

      Row() {
        if (paper.bestScore > 0) {
          Image($r('app.media.ic_award'))
            .width(15)
            .height(15)
            .fillColor($r('app.color.accent_orange'))
          Text(`最高 ${paper.bestScore} 分`)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 4 })
        } else {
          Text('还没有练习记录')
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
        }
        Blank()
        Text(this.actionText(paper))
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .padding({ left: 15, right: 15, top: 8, bottom: 8 })
          .borderRadius(10)
          .backgroundColor($r('app.color.brand_primary'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(17)
    .borderRadius(20)
    .backgroundColor($r('app.color.bg_card'))
    .border({ width: 1, color: '#66E9EEF5' })
    .shadow({ radius: 10, color: '#0A274C8A', offsetY: 2 })
    .onClick(() => {
      this.openPaper(paper)
    })
  }

  @Builder
  paperList() {
    List({ space: 12 }) {
      ForEach(this.viewModel.filteredPapers(), (paper: PaperInfo) => {
        ListItem() {
          this.paperCard(paper)
        }
      }, (paper: PaperInfo) => paper.id)
    }
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  stateArea() {
    if (this.viewModel.loading && this.viewModel.papers.length === 0) {
      Column() {
        LoadingProgress()
          .width(30)
          .height(30)
          .color($r('app.color.brand_primary'))
        Text('正在同步题库…')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ top: 8 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else if (this.viewModel.errorMessage !== '' && this.viewModel.papers.length === 0) {
      Column({ space: 8 }) {
        Text('加载失败')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(this.viewModel.errorMessage)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .textAlign(TextAlign.Center)
        Button('重新加载')
          .height(40)
          .fontSize(13)
          .fontColor($r('app.color.brand_primary_pressed'))
          .backgroundColor($r('app.color.brand_primary_soft'))
          .margin({ top: 8 })
          .onClick(() => {
            this.viewModel.loadPapers()
          })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else if (this.viewModel.filteredPapers().length === 0) {
      Column({ space: 6 }) {
        Text(this.viewModel.query.length > 0 ? '没有找到相关试卷' : '暂无试卷')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(this.viewModel.query.length > 0 ? '换个关键词或切换难度再试试' : '等待服务端发布新的练习试卷')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else {
      this.paperList()
    }
  }

  build() {
    Column({ space: 14 }) {
      Column({ space: 2 }) {
        Text('题库')
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`${this.viewModel.papers.length} 套试卷 · 联网同步考试记录`)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 8 })

      this.searchBox()
      if (this.viewModel.levels.length > 1) {
        this.levelsRow()
      }
      this.stateArea()
    }
    .width('100%')
    .height('100%')
    .padding({ left: this.bp.pick(20, 24, 32), right: this.bp.pick(20, 24, 32), bottom: 12 })
    .alignItems(HorizontalAlign.Start)
    .linearGradient({
      angle: 180,
      colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
    })
  }
}
