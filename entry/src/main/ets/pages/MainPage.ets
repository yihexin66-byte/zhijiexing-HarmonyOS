// 主页面（TabDomain）：只负责 Tab 装配，不持有子栈、不注册路由
// 每个 Tab 对应的 Feature 根页面自持 Navigation + 子栈 + 域内路由
import { HomePage } from '../features/home/view/HomePage'
import { ExamSubjectPage } from '../features/exam/view/ExamSubjectPage'
import { MinePage } from '../features/mine/view/MinePage'

/** 底部导航项：标题 + 图标（设计稿 02 组件库 /「底部导航」） */
interface TabItem {
  title: string
  icon: Resource
}

@ComponentV2
export struct MainPage {
  // 当前选中的 Tab 下标
  @Local currentIndex: number = 0
  private tabs: TabItem[] = [
    { title: '首页', icon: $r('app.media.ic_home') },
    { title: '刷题', icon: $r('app.media.ic_book') },
    { title: '我的', icon: $r('app.media.ic_user') }
  ]

  // 自定义 TabBar：图标 24 + 文字；选中主色 12 号 Medium，未选三级文字色 10 号
  @Builder
  tabBarBuilder(index: number) {
    Column({ space: 2 }) {
      Image(this.tabs[index].icon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === index
          ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
      Text(this.tabs[index].title)
        .fontSize(this.currentIndex === index ? 12 : 10)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.currentIndex === index
          ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    NavDestination() {
      // 二级导航：三个 Tab 之间的切换
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.tabBarBuilder(0))

        TabContent() {
          ExamSubjectPage()
        }
        .tabBar(this.tabBarBuilder(1))

        TabContent() {
          MinePage()
        }
        .tabBar(this.tabBarBuilder(2))
      }
      .scrollable(false)
      .barHeight(56)
      .barBackgroundColor($r('app.color.bg_secondary'))
      .divider({ strokeWidth: 0.5, color: $r('app.color.line_divider') })
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
  }
}
