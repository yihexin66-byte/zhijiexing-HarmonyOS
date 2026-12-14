/**
 * HomePage — 参考“智解星”首页重做（第一阶段）
 *
 * 保留：登录会话、推荐试卷接口、试卷点击进考试、首页自持导航栈。
 * 新增：品牌头、问候+头像、今日学习卡、快捷入口、横滑推荐练习卡。
 * 错题本 / 我的收藏属于后续阶段的二级模块，本阶段只保留入口提示，不伪造数据。
 */
import { SessionManager, SessionUser, StudyPreferences, StateKeys, RouteConstants,
  KnowledgePoint, KNOWLEDGE_POINTS, KnowledgeProgress } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { RecommendedPaperItem } from '../model/BannerModel'
import { HomeViewModel } from '../viewModel/HomeViewModel'

@ComponentV2
export struct HomePage {
  @Provider('homeStack') homeStack: NavPathStack = new NavPathStack()
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  @Local viewModel: HomeViewModel = new HomeViewModel()
  @Local sessionUser: SessionUser = SessionManager.getUser()
  @Local pref: StudyPreferences = PersistenceV2.connect(StudyPreferences, StateKeys.STUDY_PREFERENCES, () => new StudyPreferences())!
  @Local progress: KnowledgeProgress = PersistenceV2.connect(KnowledgeProgress, StateKeys.KNOWLEDGE_PROGRESS, () => new KnowledgeProgress())!

  /** 切换到“题库”Tab，由产品层 MainPage 注入 */
  @Event onGoBank: () => void = () => {}

  aboutToAppear(): void {
    this.viewModel.loadHome()
  }

  private greeting(): string {
    const hour: number = new Date().getHours()
    if (hour < 6) {
      return '夜深了'
    }
    if (hour < 12) {
      return '早上好'
    }
    if (hour < 18) {
      return '下午好'
    }
    return '晚上好'
  }

  private displayName(): string {
    return this.sessionUser.displayName !== '' ? this.sessionUser.displayName : this.sessionUser.username
  }

  private avatarSource(): ResourceStr {
    return this.sessionUser.avatarPath !== '' ? this.sessionUser.avatarPath : $r('app.media.avatar_mascot')
  }

  private goalProgress(): number {
    if (this.pref.dailyGoal <= 0) {
      return 0
    }
    return Math.min(1, this.viewModel.todayMinutes / this.pref.dailyGoal)
  }

  private showPhaseTip(name: string): void {
    this.getUIContext().getPromptAction().showToast({ message: `${name}将在下一阶段接入` })
  }

  private openPaper(item: RecommendedPaperItem): void {
    this.pageStack.pushPathByName(
      this.viewModel.getExamDetailRoute(),
      this.viewModel.getPaperRouteParam(item)
    )
  }

  private openGoal(): void {
    this.onGoBank()
  }

  private knowledgeItems(): KnowledgePoint[] {
    const unread: KnowledgePoint[] = []
    const read: KnowledgePoint[] = []
    for (let i = 0; i < KNOWLEDGE_POINTS.length; i++) {
      const point: KnowledgePoint = KNOWLEDGE_POINTS[i]
      if (this.progress.isRead(point.id)) {
        read.push(point)
      } else {
        unread.push(point)
      }
    }
    return unread.concat(read).slice(0, 3)
  }

  private knowledgeAccent(tag: string): string {
    if (tag === '状态管理' || tag === '组件') {
      return '#A78BFA'
    }
    if (tag === 'ArkUI' || tag === '数据' || tag === '安全') {
      return '#3FAE6A'
    }
    if (tag === '网络' || tag === '性能' || tag === '通知') {
      return '#FFB347'
    }
    if (tag === '并发') {
      return '#F06767'
    }
    return '#3F6FE8'
  }

  private knowledgeSoft(tag: string): string {
    if (tag === '状态管理' || tag === '组件') {
      return '#F1ECFF'
    }
    if (tag === 'ArkUI' || tag === '数据' || tag === '安全') {
      return '#E9F8E3'
    }
    if (tag === '网络' || tag === '性能' || tag === '通知') {
      return '#FFF2DF'
    }
    if (tag === '并发') {
      return '#FFECEC'
    }
    return '#EAF1FF'
  }

  @Builder
  brandHeader() {
    Row({ space: 8 }) {
      Image($r('app.media.brand_logo'))
        .width(34)
        .height(34)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)
      Text('智解星')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Blank()
      Image(this.avatarSource())
        .width(46)
        .height(46)
        .borderRadius(23)
        .border({ width: 2, color: Color.White })
        .objectFit(ImageFit.Cover)
        .onClick(() => {
          this.pageStack.pushPathByName(RouteConstants.SETTINGS, null)
        })
    }
    .width('100%')
    .height(50)
  }

  @Builder
  goalRing() {
    Stack() {
      Circle()
        .width(74)
        .height(74)
        .fill(Color.Transparent)
        .stroke('#3DFFFFFF')
        .strokeWidth(8)
      Progress({
        value: Math.round(this.goalProgress() * 100),
        total: 100,
        type: ProgressType.Ring
      })
        .width(74)
        .height(74)
        .color(Color.White)
        .style({ strokeWidth: 8 })
      Column({ space: 1 }) {
        Text(`${Math.round(this.goalProgress() * 100)}%`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text('今日目标')
          .fontSize(9)
          .fontColor('#DCE7FF')
      }
    }
    .width(88)
    .height(88)
  }

  @Builder
  todayHero() {
    Row({ space: 16 }) {
      Column() {
        Row({ space: 8 }) {
          Text('今日学习')
            .fontSize(12)
            .fontColor('#E4ECFF')
          Row({ space: 3 }) {
            Image($r('app.media.ic_fire'))
              .width(12)
              .height(12)
              .fillColor('#FFD98A')
            Text(`连续 ${this.viewModel.streak} 天`)
              .fontSize(10)
              .fontColor(Color.White)
          }
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .borderRadius(8)
          .backgroundColor('#33FFFFFF')
        }
        .width('100%')

        Row({ space: 4 }) {
          Text(`${this.viewModel.todayMinutes}`)
            .fontSize(38)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text('分钟')
            .fontSize(13)
            .fontColor('#DCE7FF')
            .margin({ top: 7 })
          Blank()
          Text(`目标 ${this.pref.dailyGoal} 分钟`)
            .fontSize(11)
            .fontColor('#CFDDFF')
            .margin({ top: 8 })
        }
        .width('100%')
        .margin({ top: 8 })

        Row() {
          Row()
            .width(`${this.goalProgress() * 100}%`)
            .height(6)
            .borderRadius(3)
            .backgroundColor(Color.White)
        }
        .width('100%')
        .height(6)
        .borderRadius(3)
        .backgroundColor('#3DFFFFFF')
        .margin({ top: 12 })

        Row({ space: 4 }) {
          Text('继续刷题')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#3F6FE8')
          Text('›')
            .fontSize(18)
            .fontColor('#3F6FE8')
        }
        .padding({ left: 14, right: 14, top: 8, bottom: 8 })
        .borderRadius(12)
        .backgroundColor(Color.White)
        .margin({ top: 14 })
        .onClick(() => {
          this.openGoal()
        })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      this.goalRing()
    }
    .width('100%')
    .padding(20)
    .borderRadius(24)
    .alignItems(VerticalAlign.Center)
    .linearGradient({
      angle: 90,
      colors: [['#4C7BF0', 0], ['#5B8CFF', 0.55], ['#7FA8FF', 1]]
    })
  }

  @Builder
  quickAction(icon: Resource, tint: ResourceColor, background: ResourceColor, label: string, action: () => void) {
    Column({ space: 7 }) {
      Column() {
        Image(icon)
          .width(23)
          .height(23)
          .fillColor(tint)
      }
      .width(48)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .borderRadius(16)
      .backgroundColor(background)

      Text(label)
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('31%')
    .onClick(action)
  }

  @Builder
  quickActions() {
    Row() {
      this.quickAction($r('app.media.ic_book'), '#3F6FE8', '#EAF1FF', '题库练习', () => {
        this.onGoBank()
      })
      this.quickAction($r('app.media.ic_flag'), '#F06767', '#FFECEC', '错题本', () => {
        this.pageStack.pushPathByName(RouteConstants.WRONG_BOOK, null)
      })
      this.quickAction($r('app.media.ic_bookmark'), '#A78BFA', '#F1ECFF', '我的收藏', () => {
        this.pageStack.pushPathByName(RouteConstants.BOOKMARKS, null)
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  sectionTitle(title: string, action: string, onAction: () => void) {
    Row() {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Blank()
      if (action.length > 0) {
        Text(action)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .padding(4)
          .onClick(onAction)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  paperCard(item: RecommendedPaperItem) {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Column() {
          Image($r('app.media.ic_book'))
            .width(18)
            .height(18)
            .fillColor('#3F6FE8')
        }
        .width(34)
        .height(34)
        .justifyContent(FlexAlign.Center)
        .borderRadius(11)
        .backgroundColor($r('app.color.brand_primary_soft'))
        Blank()
        Text(item.hasScore ? `最高 ${item.paper.bestScore}` : '未开始')
          .fontSize(10)
          .fontColor(item.hasScore ? $r('app.color.accent_green_deep') : $r('app.color.text_tertiary'))
      }
      .width('100%')

      Text(item.paper.paperName)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(19)
        .width('100%')
        .layoutWeight(1)

      Row({ space: 4 }) {
        Image($r('app.media.ic_clock'))
          .width(12)
          .height(12)
          .fillColor($r('app.color.text_tertiary'))
        Text(`${item.paper.duration} 分钟`)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
        Text(`${item.paper.questionCount} 题`)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ left: 6 })
        Blank()
        Stack() {
          Circle()
            .width(26)
            .height(26)
            .fill('#EAF1FF')
          Text('▶')
            .fontSize(9)
            .fontColor('#3F6FE8')
            .margin({ left: 1 })
        }
        .width(26)
        .height(26)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width(228)
    .height(142)
    .padding(15)
    .borderRadius(18)
    .backgroundColor($r('app.color.bg_card'))
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      this.openPaper(item)
    })
  }

  @Builder
  knowledgeRow(point: KnowledgePoint) {
    Row({ space: 11 }) {
      Column() {
        Image($r('app.media.ic_book'))
          .width(20)
          .height(20)
          .fillColor(this.knowledgeAccent(point.tag))
      }
      .width(42)
      .height(42)
      .justifyContent(FlexAlign.Center)
      .borderRadius(14)
      .backgroundColor(this.knowledgeSoft(point.tag))

      Column({ space: 3 }) {
        Row({ space: 6 }) {
          Text(point.title)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          if (this.progress.isRead(point.id)) {
            Text('已读')
              .fontSize(8)
              .fontColor($r('app.color.accent_green_deep'))
              .padding({ left: 5, right: 5, top: 1, bottom: 1 })
              .borderRadius(5)
              .backgroundColor($r('app.color.accent_green_soft'))
          }
        }
        .width('100%')
        Text(point.summary)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(`${point.minutes} 分钟`)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
      Image($r('app.media.ic_right'))
        .width(16)
        .height(16)
        .fillColor('#B39AA7B8')
    }
    .width('100%')
    .padding({ left: 10, right: 10, top: 9, bottom: 9 })
    .borderRadius(14)
    .onClick(() => {
      this.pageStack.pushPathByName(RouteConstants.KNOWLEDGE_DETAIL, point.id)
    })
  }

  @Builder
  knowledgeSection() {
    Column({ space: 10 }) {
      Row() {
        Text('知识学习')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`已学 ${this.progress.readIds.length}/${KNOWLEDGE_POINTS.length}`)
          .fontSize(10)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(6)
          .backgroundColor($r('app.color.brand_primary_soft'))
          .margin({ left: 8 })
        Blank()
        Text('全部')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .padding(4)
          .onClick(() => {
            this.pageStack.pushPathByName(RouteConstants.KNOWLEDGE_LIST, null)
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Column() {
        ForEach(this.knowledgeItems(), (point: KnowledgePoint, index: number) => {
          this.knowledgeRow(point)
          if (index < this.knowledgeItems().length - 1) {
            Divider()
              .strokeWidth(1)
              .color('#B3E9EEF5')
              .margin({ left: 63 })
          }
        }, (point: KnowledgePoint) => point.id)
      }
      .width('100%')
      .padding(6)
      .borderRadius(20)
      .backgroundColor($r('app.color.bg_card'))
      .border({ width: 1, color: '#66E9EEF5' })
      .shadow({ radius: 10, color: '#0A274C8A', offsetY: 2 })
    }
    .width('100%')
  }

  @Builder
  recommendedArea() {
    if (this.viewModel.loading && this.viewModel.recommendPapers.length === 0) {
      Row() {
        LoadingProgress()
          .width(28)
          .height(28)
          .color($r('app.color.brand_primary'))
        Text('正在加载推荐练习…')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ left: 10 })
      }
      .width('100%')
      .height(150)
      .justifyContent(FlexAlign.Center)
    } else if (this.viewModel.errorMessage !== '' && this.viewModel.recommendPapers.length === 0) {
      Column({ space: 10 }) {
        Text('推荐练习加载失败')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(this.viewModel.errorMessage)
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
          .textAlign(TextAlign.Center)
          .maxLines(2)
        Button('重新加载')
          .fontSize(12)
          .height(36)
          .backgroundColor($r('app.color.brand_primary_soft'))
          .fontColor($r('app.color.brand_primary_pressed'))
          .onClick(() => {
            this.viewModel.loadHome()
          })
      }
      .width('100%')
      .padding(20)
      .borderRadius(18)
      .backgroundColor($r('app.color.bg_card'))
      .justifyContent(FlexAlign.Center)
    } else if (this.viewModel.recommendPapers.length === 0) {
      Text('暂无可用试卷')
        .fontSize(12)
        .fontColor($r('app.color.text_tertiary'))
        .width('100%')
        .height(100)
        .textAlign(TextAlign.Center)
    } else {
      List({ space: 12 }) {
        ForEach(this.viewModel.recommendPapers, (item: RecommendedPaperItem) => {
          ListItem() {
            this.paperCard(item)
          }
        }, (item: RecommendedPaperItem) => item.paper.id)
      }
      .listDirection(Axis.Horizontal)
      .width('100%')
      .height(150)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
  }

  build() {
    Navigation(this.homeStack) {
      Scroll() {
        Column({ space: 18 }) {
          this.brandHeader()

          Column({ space: 4 }) {
            Text(`${this.greeting()}，${this.displayName()}`)
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .width('100%')
            Text('鸿蒙认证模拟考试')
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          this.todayHero()
          this.quickActions()
          this.knowledgeSection()

          this.sectionTitle('推荐练习', '全部题库', () => {
            this.onGoBank()
          })
          this.recommendedArea()
          Blank().height(12)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 6, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .linearGradient({
        angle: 180,
        colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
      })
    }
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}
