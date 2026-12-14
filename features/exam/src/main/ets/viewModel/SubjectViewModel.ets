/**
 * SubjectViewModel — 考试科目页 ViewModel（viewModel 层）
 *
 * 【分层约束】
 *   1. @ObservedV2 class，继承 common/base/BaseViewModel
 *   2. 状态一律 @Trace，变更自动驱动 View 刷新
 *   3. 异步业务方法返回 common/base/Result
 *   4. 本文件零 UI 组件、零 @Builder、零导航栈操作（导航留在 View 层）
 *
 * 【数据来源】
 *   真实后端（PaperService → BaseService → httpClient）；
 *   科目聚合复用 common/utils/PaperUtils 的 groupByCategory 纯函数（已测，不重写）。
 *   Service 经构造器注入：日常无感知，单测可塞入假 Service。
 */
import { BaseViewModel } from '@zhititong/common'
import { Result } from '@zhititong/common'
import { Logger } from '@zhititong/common'
import { CategoryGroup, groupByCategory } from '@zhititong/common'
import { PaperService } from '@zhititong/common'
import { PaperInfo } from '@zhititong/common'

@ObservedV2
export class SubjectViewModel extends BaseViewModel {
  // 科目分组列表（旧科目页 / 单测仍在用）
  @Trace categories: CategoryGroup[] = []

  // 题库主页：全量试卷 + 搜索 / 难度筛选
  @Trace papers: PaperInfo[] = []
  @Trace query: string = ''
  @Trace levels: string[] = []
  @Trace selectedLevel: string = ''

  private paperService: PaperService

  constructor(service: PaperService = new PaperService()) {
    super()
    this.logger = new Logger('[SubjectViewModel]')
    this.paperService = service
  }

  /** 题库主页加载：一次取回全部试卷并生成难度筛选项 */
  async loadPapers(): Promise<Result<PaperInfo[]>> {
    this.clearError()
    this.setLoading(true)
    try {
      const papers: PaperInfo[] = await this.paperService.getPapers()
      this.papers = papers
      this.categories = groupByCategory(papers)
      this.levels = this.collectLevels(papers)
      this.logger.info(`题库加载成功，共 ${papers.length} 套试卷`)
      return Result.ok<PaperInfo[]>(papers)
    } catch (e) {
      const errorMsg = (e as Error).message || '题库加载失败，请稍后重试'
      this.setError(errorMsg)
      this.logger.error(`题库加载失败：${errorMsg}`)
      return Result.fail<PaperInfo[]>(-1, errorMsg)
    } finally {
      this.setLoading(false)
    }
  }

  private collectLevels(papers: PaperInfo[]): string[] {
    const unique: string[] = []
    for (let i = 0; i < papers.length; i++) {
      const level: string = papers[i].levelName
      if (level !== '' && !unique.includes(level)) {
        unique.push(level)
      }
    }
    return unique
  }

  setQuery(value: string): void {
    this.query = value
  }

  setLevel(value: string): void {
    this.selectedLevel = value
  }

  filteredPapers(): PaperInfo[] {
    const keyword: string = this.query.trim().toLowerCase()
    const result: PaperInfo[] = []
    for (let i = 0; i < this.papers.length; i++) {
      const paper: PaperInfo = this.papers[i]
      const matchesQuery: boolean = keyword === '' ||
        paper.paperName.toLowerCase().includes(keyword) ||
        paper.categoryName.toLowerCase().includes(keyword) ||
        paper.levelName.toLowerCase().includes(keyword)
      const matchesLevel: boolean = this.selectedLevel === '' || paper.levelName === this.selectedLevel
      if (matchesQuery && matchesLevel) {
        result.push(paper)
      }
    }
    return result
  }

  /**
   * 加载科目分组（真实接口取全量试卷后按 categoryName 聚合计数）
   */
  async loadCategories(): Promise<Result<CategoryGroup[]>> {
    this.clearError()
    this.setLoading(true)
    try {
      const all = await this.paperService.getPapers()
      const groups = groupByCategory(all)
      this.categories = groups
      this.logger.info(`科目分组加载成功，共 ${groups.length} 个科目`)
      return Result.ok<CategoryGroup[]>(groups)
    } catch (e) {
      const errorMsg = (e as Error).message || '科目加载失败，请稍后重试'
      this.setError(errorMsg)
      this.logger.error(`科目分组加载失败：${errorMsg}`)
      return Result.fail<CategoryGroup[]>(-1, errorMsg)
    } finally {
      this.setLoading(false)
    }
  }
}
