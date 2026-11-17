// @zhititong/exam 对外出口：只导出别的模块确实需要直接引用的类
// 页面跳转走各自模块 route_map.json 注册的系统路由表，这里不导出路由页面
// 科目页由产品层 MainPage 作为"刷题"Tab 内容直接装配
export { ExamSubjectPage } from './src/main/ets/view/ExamSubjectPage'
// ExamService 与其返回类型已下沉 @zhititong/common（mine 模块也要用），这里按包名转导出
export { ExamService } from '@zhititong/common'
export { AttemptInfo, SubmitResult, ReviewQuestionDetail, ReviewDetail, AttemptRecord,
  AttemptPage, CertificateItem, StartExamRequest, SaveAnswerRequest, SubmitRequest,
  TabSwitchRequest, TabSwitchResult } from '@zhititong/common'
export { SubjectViewModel } from './src/main/ets/viewModel/SubjectViewModel'
export { ExamListViewModel } from './src/main/ets/viewModel/ExamListViewModel'
export { ExamDetailViewModel } from './src/main/ets/viewModel/ExamDetailViewModel'
export { ResultViewModel } from './src/main/ets/viewModel/ResultViewModel'
export { ReviewViewModel } from './src/main/ets/viewModel/ReviewViewModel'
