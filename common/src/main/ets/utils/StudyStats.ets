import { AttemptRecord } from '../service/ExamService'

/** 单个自然日的学习时长（分钟） */
export interface StudyDayPoint {
  key: string
  label: string
  minutes: number
  isToday: boolean
}

/** 首页 / 成长页共用的学习统计快照 */
export interface StudyStatsSummary {
  todayMinutes: number
  weekMinutes: number
  totalMinutes: number
  streak: number
  days: StudyDayPoint[]
}

const DAY_LABELS: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']

function dateKey(date: Date): string {
  const month: string = `${date.getMonth() + 1}`.padStart(2, '0')
  const day: string = `${date.getDate()}`.padStart(2, '0')
  return `${date.getFullYear()}-${month}-${day}`
}

function parseStartTime(value: string): Date | undefined {
  if (value === '') {
    return undefined
  }
  const date: Date = new Date(value.replace(' ', 'T'))
  if (Number.isNaN(date.getTime())) {
    return undefined
  }
  return date
}

/** 从考试记录计算今日、近 7 天、累计与连续学习天数（按交卷用时折算） */
export function computeStudyStats(records: AttemptRecord[]): StudyStatsSummary {
  const today: Date = new Date()
  const todayKey: string = dateKey(today)
  const minutesByDay: Map<string, number> = new Map<string, number>()

  for (let i = 0; i < records.length; i++) {
    const record: AttemptRecord = records[i]
    const date: Date | undefined = parseStartTime(record.startTime)
    if (date === undefined) {
      continue
    }
    const key: string = dateKey(date)
    const minutes: number = Math.floor(record.usedTime / 60)
    minutesByDay.set(key, (minutesByDay.get(key) ?? 0) + minutes)
  }

  const days: StudyDayPoint[] = []
  let weekMinutes: number = 0
  for (let offset = 6; offset >= 0; offset--) {
    const date: Date = new Date(today.getFullYear(), today.getMonth(), today.getDate() - offset)
    const key: string = dateKey(date)
    const minutes: number = minutesByDay.get(key) ?? 0
    weekMinutes += minutes
    days.push({
      key: key,
      label: DAY_LABELS[date.getDay()],
      minutes: minutes,
      isToday: key === todayKey
    })
  }

  let totalMinutes: number = 0
  minutesByDay.forEach((minutes: number) => {
    totalMinutes += minutes
  })

  // 连续天数：今天有记录从今天起算；否则从昨天起算，再逐日向前检查
  let cursor: number = minutesByDay.has(todayKey) ? 0 : 1
  let streak: number = 0
  while (cursor < 365) {
    const date: Date = new Date(today.getFullYear(), today.getMonth(), today.getDate() - cursor)
    if (!minutesByDay.has(dateKey(date))) {
      break
    }
    streak++
    cursor++
  }

  return {
    todayMinutes: minutesByDay.get(todayKey) ?? 0,
    weekMinutes: weekMinutes,
    totalMinutes: totalMinutes,
    streak: streak,
    days: days
  }
}
