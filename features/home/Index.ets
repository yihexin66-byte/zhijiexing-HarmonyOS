// @zhititong/home 对外出口：只导出别的模块需要直接引用的类
// 首页由产品层 MainPage 作为 Tab 内容直接装配，没有被路由名打开的页面，不需要 route_map.json
export { HomePage } from './src/main/ets/view/HomePage'
export { HomeViewModel } from './src/main/ets/viewModel/HomeViewModel'
