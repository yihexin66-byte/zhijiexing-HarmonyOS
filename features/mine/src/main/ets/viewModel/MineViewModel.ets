/**
 * MineViewModel — 个人中心 ViewModel（viewModel 层）
 *
 * 【分层约束】
 *   1. @ObservedV2 class，继承 common/base/BaseViewModel
 *   2. 状态一律 @Trace，变更自动驱动 View 刷新
 *   3. 异步业务方法返回 common/base/Result
 *   4. 本文件零 UI 组件、零 @Builder、零导航栈操作（导航留在 View 层）
 *
 * 【职责边界（刻意保持轻量）】
 *   mine 是最薄的模块：只管用户信息一项动态数据（Mock 占位，项目 6 接真数据）；
 *   四个设置项为纯静态展示，不为其建 Model/数据源（避免为 MVVM 而 MVVM）；
 *   退出登录的 pageStack.clear() 属导航，留在 View 层。
 */
import { BaseViewModel } from '@zhititong/common'
import { Result } from '@zhititong/common'
import { Logger } from '@zhititong/common'
import { ExamService, AttemptPage, CertificateItem, StudyStatsSummary, computeStudyStats } from '@zhititong/common'
import { MineUserModel } from '../model/MineUserModel'

@ObservedV2
export class MineViewModel extends BaseViewModel {
  // 用户信息（Mock 占位，项目 6 换真实接口后此字段直接更新）
  @Trace user: MineUserModel = new MineUserModel('', '')

  // 我的页概览：统计卡与今日目标
  @Trace todayMinutes: number = 0
  @Trace totalMinutes: number = 0
  @Trace attemptCount: number = 0
  @Trace passedCount: number = 0
  @Trace certificateCount: number = 0
  @Trace dailyGoal: number = 60

  private examService: ExamService

  constructor(examService: ExamService = new ExamService()) {
    super()
    this.logger = new Logger('[MineViewModel]')
    this.examService = examService
  }

  /** 个人页概览：失败时保持默认 0，不阻断用户资料展示 */
  async loadOverview(): Promise<void> {
    try {
      const page: AttemptPage = await this.examService.getAttempts(1, 50)
      const certificates: CertificateItem[] = await this.examService.getCertificates()
      const summary: StudyStatsSummary = computeStudyStats(page.records)
      this.todayMinutes = summary.todayMinutes
      this.totalMinutes = summary.totalMinutes
      this.attemptCount = page.records.length
      this.certificateCount = certificates.length

      let passed: number = 0
      for (let i = 0; i < page.records.length; i++) {
        if (page.records[i].passed) {
          passed++
        }
      }
      this.passedCount = passed
    } catch (e) {
      this.logger.warn(`个人页概览加载失败：${(e as Error).message}`)
    }
  }

  goalProgress(): number {
    if (this.dailyGoal <= 0) {
      return 0
    }
    return Math.min(1, this.todayMinutes / this.dailyGoal)
  }

  totalHoursText(): string {
    const hours: number = this.totalMinutes / 60
    if (hours >= 10) {
      return `${Math.floor(hours)}h`
    }
    return `${Math.floor(hours * 10) / 10}h`
  }

  /**
   * 加载用户信息（当前走 Mock 占位，项目 6 换网络请求时 View 层零改动）
   */
  async loadUserInfo(): Promise<Result<MineUserModel>> {
    this.clearError()
    this.setLoading(true)
    try {
      this.user = this.mockUser()
      this.logger.info(`用户信息加载完成：${this.user.nickname}`)
      return Result.ok<MineUserModel>(this.user)
    } catch (e) {
      const errorMsg = '用户信息加载失败，请稍后重试'
      this.setError(errorMsg)
      this.logger.error(errorMsg)
      return Result.fail<MineUserModel>(-1, errorMsg)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * Mock 占位用户（项目 6 移除，改调真实接口）
   */
  private mockUser(): MineUserModel {
    return new MineUserModel('用户名', '个性签名')
  }
}
