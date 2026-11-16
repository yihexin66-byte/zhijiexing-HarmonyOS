// 主页面（TabDomain）：只负责 Tab 装配，不持有子栈、不注册路由
// 每个 Tab 对应的 Feature 根页面自持 Navigation + 子栈 + 域内路由
import { CommonConstants } from '@zhititong/common'
import { HomePage } from '../features/home/view/HomePage'
import { ExamSubjectPage } from '../features/exam/view/ExamSubjectPage'
import { MinePage } from '../features/mine/view/MinePage'

@ComponentV2
export struct MainPage {
  // 当前选中的 Tab 下标
  @Local currentIndex: number = 0

  // 自定义 TabBar：系统符号图标 + 文字，选中换主色并加字重
  // iOS 口径：底栏半透明毛玻璃 + 发丝顶线，图标 24、文字 11（iOS caption1），未选中用 systemGray
  // symbol 传资源标识字符串（如 'sys.symbol.house'），$r() 在渲染上下文解析
  @Builder
  tabBarBuilder(title: string, symbol: string, index: number) {
    Column({ space: 2 }) {
      SymbolGlyph($r(symbol))
        .fontSize(24)
        .fontColor([this.currentIndex === index
          ? CommonConstants.COLOR_PRIMARY
          : CommonConstants.COLOR_TEXT_HINT])

      Text(title)
        .fontSize(11)                                       // iOS 底栏文字 11，比正文再小一级
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentIndex === index
          ? CommonConstants.COLOR_PRIMARY
          : CommonConstants.COLOR_TEXT_HINT)
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      // 点击标签 → 更新 currentIndex → Tabs 切换到对应页
      this.currentIndex = index
    })
  }

  build() {
    NavDestination() {
      // 二级导航：三个 Tab 之间的切换
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.tabBarBuilder('首页', 'sys.symbol.house', 0))

        TabContent() {
          ExamSubjectPage()
        }
        .tabBar(this.tabBarBuilder('刷题', 'sys.symbol.book', 1))

        TabContent() {
          MinePage()
        }
        .tabBar(this.tabBarBuilder('我的', 'sys.symbol.person', 2))
      }
      .scrollable(false)
      // iOS 底栏：半透明白 + 毛玻璃（COMPONENT_THICK），内容滚到底时会从栏底透出，选中态仍只靠主色 + 字重
      .barBackgroundColor(CommonConstants.COLOR_BG_GLASS)
      .barBackgroundBlurStyle(BlurStyle.COMPONENT_THICK)
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
  }
}
