/** 学习偏好：每日目标和学习方向，由设置页写入，首页 / 成长 / 我的共同消费 */
@ObservedV2
export class StudyPreferences {
  @Trace dailyGoal: number = 60
  @Trace direction: string = 'HarmonyOS 应用开发'
}

export const DAILY_GOAL_OPTIONS: number[] = [30, 45, 60, 90, 120]

export const DIRECTION_OPTIONS: string[] = ['HarmonyOS 应用开发', 'Python 基础', '前端开发']
