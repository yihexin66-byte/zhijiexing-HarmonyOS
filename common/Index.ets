export { BaseViewModel } from './src/main/ets/base/BaseViewModel';
export { Result } from './src/main/ets/base/Result';
export { CommonConstants } from './src/main/ets/constants/CommonConstants';
export { RouteConstants } from './src/main/ets/constants/RouteConstants';
export { StateKeys } from './src/main/ets/constants/StateKeys';
export { Logger } from './src/main/ets/log/Logger';
export { MOCK_PAPER, MOCK_PAPERS, MOCK_QUESTIONS } from './src/main/ets/mock/MockExamData';
export { MOCK_RESULT } from './src/main/ets/mock/MockResultData';
export { OptionItem, QuestionItem, PaperInfo, AnswerItem, ExamResult } from './src/main/ets/models/QuestionModel';
// 状态模型
export { FontSetting, FONT_LEVELS, FontLevel } from './src/main/ets/models/FontSetting';
export { StudyPreferences, DAILY_GOAL_OPTIONS, DIRECTION_OPTIONS } from './src/main/ets/models/StudyPreferences';
export { KnowledgeProgress } from './src/main/ets/models/KnowledgeProgress';
export { SavedQuestion, SavedQuestionStore } from './src/main/ets/models/SavedQuestionStore';
export { KnowledgeSection, KnowledgePoint, KNOWLEDGE_POINTS, knowledgeById } from './src/main/ets/data/KnowledgeData';
export { BackgroundMonitor } from './src/main/ets/models/BackgroundMonitor';
export { CategoryGroup, getRandomPapers, groupByCategory, filterByCategory } from './src/main/ets/utils/PaperUtils';
export { formatDuration, formatCountdown } from './src/main/ets/utils/TimeUtils';
export { StudyDayPoint, StudyStatsSummary, computeStudyStats } from './src/main/ets/utils/StudyStats';
export { questionTypeLabel, submitTypeLabel } from './src/main/ets/utils/ExamUtils';
export { ValidationResult, ValidationUtil } from './src/main/ets/utils/ValidationUtil';
// 断点系统（8-2）
export { Breakpoints, BreakpointState } from './src/main/ets/adaptive/Breakpoint';
export { BreakpointSystem } from './src/main/ets/adaptive/BreakpointSystem';
// 全局配置与网络层基础设施（6-1）
export { AppConfig } from './src/main/ets/config/AppConfig';
export { RequestConfig, HttpResult, Interceptor } from './src/main/ets/network/types';
export { TokenProvider } from './src/main/ets/network/interceptors';
export { httpClient, setTokenProvider } from './src/main/ets/network/http';
export { BaseService, ApiResponse } from './src/main/ets/base/BaseService';
// 会话与持久化（6-2）
export { PreferencesUtil } from './src/main/ets/utils/PreferencesUtil';
export { SessionUser, SessionUserData } from './src/main/ets/session/SessionUser';
export { SessionManager } from './src/main/ets/session/SessionManager';
export { FormSessionStore, FormSessionSnapshot } from './src/main/ets/session/FormSessionStore';
export { Typography } from './src/main/ets/theme/Typography';
// 组件库（8-3）
export { OptionCard, OptionState, reviewOptionState } from './src/main/ets/components/OptionCard';
export { ZtButton, ButtonKind } from './src/main/ets/components/ZtButton';
export { ZtInput } from './src/main/ets/components/ZtInput';
export { ZtTag, TagTone } from './src/main/ets/components/ZtTag';
export { ZtProgressBar } from './src/main/ets/components/ZtProgressBar';
export { AnswerCardCell, CellState } from './src/main/ets/components/AnswerCardCell';
export { CountdownBadge } from './src/main/ets/components/CountdownBadge';
// 组件版 formatCountdown 支持超 1 小时 h:mm:ss；与既有 TimeUtils.formatCountdown（业务在用）同名，
// 桶文件按别名导出避免重名冲突（CountdownBadge.ets 文件内仍按参数表原名导出 formatCountdown）。
export { formatCountdown as formatCountdownBadge } from './src/main/ets/components/CountdownBadge';
export { PaperSummaryCard } from './src/main/ets/components/PaperSummaryCard';
export { PaperListRow } from './src/main/ets/components/PaperListRow';
export { SubjectTile } from './src/main/ets/components/SubjectTile';
export { RecordRow } from './src/main/ets/components/RecordRow';
export { CertificateCard } from './src/main/ets/components/CertificateCard';
export { SettingRow } from './src/main/ets/components/SettingRow';
export { TitleBar } from './src/main/ets/components/TitleBar';
export { EmptyState, EmptyKind } from './src/main/ets/components/EmptyState';
// 共用业务服务（8-6 三层架构下沉）：首页 / 科目 / 考卷列表都用它，不得在 features 之间互相导入
export { PaperService } from './src/main/ets/service/PaperService';
// 考试业务服务（8-6 三层架构下沉）："我的"域记录/证书页与 ViewModel 也要用它的返回类型
export { ExamService, AttemptInfo, SubmitResult, ReviewQuestionDetail, ReviewDetail, AttemptRecord, AttemptPage, CertificateItem, StartExamRequest, SaveAnswerRequest, SubmitRequest, TabSwitchRequest, TabSwitchResult } from './src/main/ets/service/ExamService';
