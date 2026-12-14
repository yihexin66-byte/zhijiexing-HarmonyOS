import { BaseViewModel, Logger, ExamService, AttemptPage, AttemptRecord, CertificateItem,
  StudyDayPoint, StudyStatsSummary, computeStudyStats } from '@zhititong/common'

@ObservedV2
export class GrowthViewModel extends BaseViewModel {
  @Trace todayMinutes: number = 0
  @Trace weekMinutes: number = 0
  @Trace totalMinutes: number = 0
  @Trace streak: number = 0
  @Trace dailyGoal: number = 60
  @Trace days: StudyDayPoint[] = []
  @Trace records: AttemptRecord[] = []
  @Trace recentRecords: AttemptRecord[] = []
  @Trace certificateCount: number = 0
  @Trace averageScore: number = 0
  @Trace highestScore: number = 0
  @Trace passedCount: number = 0
  @Trace bestPaper: string = ''

  private examService: ExamService

  constructor(examService: ExamService = new ExamService()) {
    super()
    this.logger = new Logger('[GrowthViewModel]')
    this.examService = examService
  }

  async load(): Promise<void> {
    this.clearError()
    this.setLoading(true)
    try {
      const page: AttemptPage = await this.examService.getAttempts(1, 50)
      const certificates: CertificateItem[] = await this.examService.getCertificates()
      this.records = page.records
      this.recentRecords = page.records.slice(0, 3)
      this.certificateCount = certificates.length

      const summary: StudyStatsSummary = computeStudyStats(page.records)
      this.todayMinutes = summary.todayMinutes
      this.weekMinutes = summary.weekMinutes
      this.totalMinutes = summary.totalMinutes
      this.streak = summary.streak
      this.days = summary.days

      this.calculateExamStats()
      this.logger.info(`成长数据加载完成：${page.records.length} 条记录，${certificates.length} 张证书`)
    } catch (e) {
      const message: string = (e as Error).message || '成长数据加载失败，请稍后重试'
      this.setError(message)
      this.logger.warn(`成长数据加载失败：${message}`)
    } finally {
      this.setLoading(false)
    }
  }

  private calculateExamStats(): void {
    if (this.records.length === 0) {
      this.averageScore = 0
      this.highestScore = 0
      this.passedCount = 0
      this.bestPaper = ''
      return
    }

    let scoreSum: number = 0
    let highest: number = 0
    let passed: number = 0
    let bestPaper: string = ''
    for (let i = 0; i < this.records.length; i++) {
      const record: AttemptRecord = this.records[i]
      scoreSum += record.score
      if (record.passed) {
        passed++
      }
      if (record.score >= highest) {
        highest = record.score
        bestPaper = record.paperName
      }
    }
    this.averageScore = Math.floor(scoreSum / this.records.length)
    this.highestScore = highest
    this.passedCount = passed
    this.bestPaper = bestPaper
  }

  weeklyMax(): number {
    let maxValue: number = this.dailyGoal
    for (let i = 0; i < this.days.length; i++) {
      maxValue = Math.max(maxValue, this.days[i].minutes)
    }
    return Math.max(1, maxValue)
  }

  barHeight(minutes: number): number {
    return 6 + 84 * Math.min(1, Math.max(0, minutes / this.weeklyMax()))
  }

  averageProgress(): number {
    return Math.min(1, Math.max(0, this.averageScore / 100))
  }

  formatMinutes(minutes: number): string {
    if (minutes < 60) {
      return `${minutes} 分钟`
    }
    const hours: number = Math.floor(minutes / 60)
    const rest: number = minutes % 60
    return rest === 0 ? `${hours} 小时` : `${hours} 小时 ${rest} 分`
  }

  formatHours(minutes: number): string {
    const hours: number = minutes / 60
    if (hours >= 10) {
      return `${Math.floor(hours)}`
    }
    return `${Math.floor(hours * 10) / 10}`
  }

  usedTimeText(seconds: number): string {
    const minutes: number = Math.floor(seconds / 60)
    const rest: number = seconds % 60
    if (minutes <= 0) {
      return `${rest} 秒`
    }
    return `${minutes} 分 ${rest} 秒`
  }

  submitTypeText(value: string): string {
    return value === 'TAB_SWITCH' ? '切屏交卷' : '正常交卷'
  }

  suggestion(): string {
    if (this.records.length === 0) {
      return '完成第一套试卷，开始记录你的成长曲线'
    }
    if (this.averageScore >= 85) {
      return '状态稳定，保持节奏冲击更高分'
    }
    if (this.averageScore >= 60) {
      return '基础已过关，重点复盘错题再提分'
    }
    return '先把错题本刷一遍，正确率会提升更快'
  }
}
