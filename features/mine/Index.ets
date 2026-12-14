// @zhititong/mine 对外出口：只导出别的模块确实需要直接引用的类
// 页面跳转走系统路由表，这里不导出路由页面
// "我的"页由产品层 MainPage 作为 Tab 内容直接装配
export { MinePage } from './src/main/ets/view/MinePage'
export { GrowthPage } from './src/main/ets/view/GrowthPage'
export { MineViewModel } from './src/main/ets/viewModel/MineViewModel'
export { GrowthViewModel } from './src/main/ets/viewModel/GrowthViewModel'
// 产品层单测直接用这两个 ViewModel（剧本只写了 MinePage / MineViewModel 两行）
export { AttemptRecordViewModel } from './src/main/ets/viewModel/AttemptRecordViewModel'
export { CertificateViewModel } from './src/main/ets/viewModel/CertificateViewModel'
