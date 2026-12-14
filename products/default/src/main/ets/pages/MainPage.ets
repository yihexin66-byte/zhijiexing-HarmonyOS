// 主页面（TabDomain）：只负责 Tab 装配，不持有子栈、不注册路由
// 每个 Tab 对应的 Feature 根页面自持 Navigation + 子栈 + 域内路由
// 实训 8-5 卡A：lg 换左侧导航栏（同一份 TabContent，Tabs.barHeight 置 0 隐藏底部栏）；
// sm / md 保持底部导航且外观与 8-4 完全一致。断点只读，只用 bp.pick + if 切 @Builder。
import { HomePage } from '@zhititong/home'
import { ExamSubjectPage } from '@zhititong/exam'
import { GrowthPage, MinePage } from '@zhititong/mine'
import { BreakpointState, BreakpointSystem, Breakpoints, Logger, RouteConstants } from '@zhititong/common'
import { CardEntryRequest, getCardEntryRequest } from '../entryability/CardEntry'

const logger: Logger = new Logger('CardEntry')

/** 底部导航项：标题 + 图标（设计稿 02 组件库 /「底部导航」） */
interface TabItem {
  title: string
  icon: Resource
}

@ComponentV2
export struct MainPage {
  // 当前选中的 Tab 下标（底部导航与侧边导航共用，仍由 Tabs.onChange 维护）
  @Local currentIndex: number = 0
  private tabs: TabItem[] = [
    { title: '首页', icon: $r('app.media.ic_home') },
    { title: '题库', icon: $r('app.media.ic_book') },
    { title: '成长', icon: $r('app.media.ic_growth') },
    { title: '我的', icon: $r('app.media.ic_user') }
  ]

  // lg 侧边导航点击切页用；sm / md 底部栏点击由 Tabs 自带能力处理
  private tabsController: TabsController = new TabsController()

  // 断点（只读）
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // 根栈：卡片入口要把考试页压到根栈上
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()
  // 待处理的卡片入口请求（EntryAbility 登记）
  @Local cardEntry: CardEntryRequest = getCardEntryRequest()

  aboutToAppear(): void {
    // 冷启动、登录后进入：请求在主页面出现之前就已登记，先检查一次
    this.consumeCardEntry()
  }

  @Monitor('cardEntry.paperId')
  onCardEntryChanged(): void {
    // 热启动：主页面已经显示，新的请求到达时再消费
    this.consumeCardEntry()
  }

  /** 消费卡片入口请求：只处理一次，已有考试时不叠加第二场 */
  private consumeCardEntry(): void {
    const paperId: string = this.cardEntry.paperId
    if (paperId === '') {
      return
    }
    // 先清空，保证同一个请求只被消费一次
    this.cardEntry.paperId = ''
    if (this.pageStack.getAllPathName().includes(RouteConstants.EXAM_DETAIL)) {
      logger.info('已有进行中的考试，忽略卡片入口')
      this.getUIContext().getPromptAction().showToast({ message: '请先完成当前考试' })
      return
    }
    logger.info(`卡片入口：进入试卷 paperId=${paperId}`)
    this.pageStack.pushPathByName(RouteConstants.EXAM_DETAIL, paperId)
  }

  private isSideNav(): boolean {
    return this.bp.current === Breakpoints.LG
  }

  // 自定义 TabBar：图标 24 + 文字；选中主色 12 号 Medium，未选三级文字色 10 号
  @Builder
  tabBarBuilder(index: number) {
    Column({ space: 3 }) {
      Image(this.tabs[index].icon)
        .width(22)
        .height(22)
        .fillColor(this.currentIndex === index
          ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
      Text(this.tabs[index].title)
        .fontSize(10)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.currentIndex === index
          ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  // lg 侧边导航一项：80×64，图标 24 + 文字 12；选中 brand_primary_soft 底 + 主色
  @Builder
  sideNavItem(index: number) {
    Column({ space: 4 }) {
      Image(this.tabs[index].icon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === index
          ? $r('app.color.brand_primary') : $r('app.color.text_secondary'))
      Text(this.tabs[index].title)
        .fontSize(12)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.currentIndex === index
          ? $r('app.color.brand_primary') : $r('app.color.text_secondary'))
    }
    .width(80)
    .height(64)
    .borderRadius($r('app.float.radius_md'))
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentIndex === index
      ? $r('app.color.brand_primary_soft') : Color.Transparent)
    .onClick(() => {
      // 与底部导航共用 currentIndex：切页仍走 Tabs.onChange 回写
      this.tabsController.changeIndex(index)
    })
  }

  // lg 左侧导航栏：宽 104、bg_secondary，顶部应用标识 48 + 24 留白，下接三个导航项
  @Builder
  sideNav() {
    Column() {
      Image($r('app.media.ic_app'))
        .width(48)
        .height(48)
        .margin({ top: 16 })
      Blank().height(24)
      ForEach(this.tabs, (item: TabItem, index: number) => {
        this.sideNavItem(index)
      }, (item: TabItem) => item.title)
    }
    .width(104)
    .height('100%')
    .alignItems(HorizontalAlign.Center)
    .backgroundColor($r('app.color.bg_secondary'))
  }

  build() {
    NavDestination() {
      Row() {
        // 一多写法③：结构不同用 if 切 @Builder——lg 左侧导航栏，sm / md 无侧栏
        if (this.isSideNav()) {
          this.sideNav()
        }

        // 二级导航：四个 Tab 之间的切换（lg 时底部栏高度置 0、去分割线，只留侧栏）
        Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
          TabContent() {
            HomePage({
              onGoBank: () => {
                this.tabsController.changeIndex(1)
              }
            })
          }
          .tabBar(this.tabBarBuilder(0))

          TabContent() {
            ExamSubjectPage()
          }
          .tabBar(this.tabBarBuilder(1))

          TabContent() {
            GrowthPage()
          }
          .tabBar(this.tabBarBuilder(2))

          TabContent() {
            MinePage({
              onGoGrowth: () => {
                this.tabsController.changeIndex(2)
              }
            })
          }
          .tabBar(this.tabBarBuilder(3))
        }
        .scrollable(true)
        // 一多写法①：数值随断点变（56/56/0；分割线 0.5/0.5/0）
        .barHeight(this.bp.pick(56, 56, 0))
        .barBackgroundColor($r('app.color.bg_secondary'))
        .divider({ strokeWidth: this.bp.pick(0.5, 0.5, 0), color: $r('app.color.line_divider') })
        .onChange((index: number) => {
          this.currentIndex = index
        })
        .layoutWeight(1)
        .height('100%')
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
  }
}
// 系统路由表入口：RouteConstants.MAIN
// route_map.json 的 buildFunction 指向这里，登录页 replacePathByName('app.Main') 按名字找到本页
@Builder
export function MainPageBuilder() {
  MainPage()
}
