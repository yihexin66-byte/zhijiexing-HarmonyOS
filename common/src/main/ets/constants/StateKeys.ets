/** 应用级状态 key 集中管理：防拼写漂移、防同 key 不同类型 connect */
export class StateKeys {
  static readonly FONT_SETTING: string = 'font_setting'
  static readonly BACKGROUND_MONITOR: string = 'background_monitor'
  static readonly SESSION_USER: string = 'session_user'
  static readonly BREAKPOINT: string = 'breakpoint'
  static readonly STUDY_PREFERENCES: string = 'study_preferences'
  static readonly KNOWLEDGE_PROGRESS: string = 'knowledge_progress'
  static readonly SAVED_QUESTIONS: string = 'saved_questions'
}