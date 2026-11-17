// 应用唯一入口（唯一 @Entry）
// RootDomain 只负责两件事：创建根栈 pageStack、首屏显示登录页
// 三层架构后，页面分散在 login / home / exam / mine 四个业务模块里：
// 根栈不再写 navDestination 路由分发，而是由各模块 route_map.json 注册的系统路由表按名字找到页面
import { LoginPage } from '@zhititong/login'

@Entry
@ComponentV2
struct AppNavigation {
  // 一级导航：根栈。@Provider 提供给全局，任意层级用 @Consumer('pageStack') 直接消费
  @Provider('pageStack') pageStack: NavPathStack = new NavPathStack()

  build() {
    // 首屏：登录页作为根栈底（栈空时显示的内容页）
    Navigation(this.pageStack) {
      LoginPage()
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
  }
}
