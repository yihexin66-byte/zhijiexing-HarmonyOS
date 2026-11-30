import { Want } from '@kit.AbilityKit'
import { FormExtensionAbility, formBindingData, formInfo, formProvider } from '@kit.FormKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { Logger, FormSessionStore, FormSessionSnapshot, PaperService, PaperInfo, getRandomPapers,
  setTokenProvider } from '@zhititong/common'
import { CardPaper, RecommendCardData } from './RecommendCardData'

// 卡片请求的时间预算，留在提供方生命周期允许的范围内
const REQUEST_BUDGET_MS: number = 5000

export default class RecommendFormAbility extends FormExtensionAbility {
  private logger: Logger = new Logger('RecommendForm')
  private paperService: PaperService = new PaperService()
  // 正在请求中的卡片，避免连续点击发起多次请求
  private pending: Set<string> = new Set()

  onAddForm(want: Want): formBindingData.FormBindingData {
    // 先返回“加载中”，再异步请求真实数据推送给这张卡片
    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string
    const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string
    const dimension = want.parameters?.[formInfo.FormParam.DIMENSION_KEY] as number
    this.logger.info(`onAddForm：formId=${formId}，name=${formName}，dimension=${dimension}`)
    if (formId) {
      // 记录尺寸：之后的刷新事件只带 formId，要靠这条记录决定推荐几套
      try {
        new FormSessionStore(this.context).setFormDimension(formId, dimension)
      } catch (e) {
        this.logger.warn(`记录卡片尺寸失败：${(e as Error).message}`)
      }
      this.refresh(formId)
    }
    return formBindingData.createFormBindingData(new RecommendCardData())
  }

  onUpdateForm(formId: string): void {
    this.refresh(formId)
  }

  onFormEvent(formId: string, _message: string): void {
    this.logger.info(`onFormEvent：formId=${formId}`)
    this.refresh(formId)
  }

  onRemoveForm(formId: string): void {
    this.logger.info(`onRemoveForm：formId=${formId}`)
    try {
      new FormSessionStore(this.context).removeFormId(formId)
    } catch (e) {
      this.logger.warn(`注销卡片实例失败：${(e as Error).message}`)
    }
  }

  /** 登记卡片实例，供 App 在登录、退出时主动推送 */
  private registerForm(formId: string): void {
    try {
      new FormSessionStore(this.context).addFormId(formId)
    } catch (e) {
      this.logger.warn(`登记卡片实例失败：${(e as Error).message}`)
    }
  }

  /** 读取会话 → 请求试卷 → 推送给指定卡片 */
  private async refresh(formId: string): Promise<void> {
    // 同一张卡片的请求未结束时，忽略连续点击
    if (this.pending.has(formId)) {
      this.logger.info(`请求进行中，忽略重复刷新：formId=${formId}`)
      return
    }
    this.pending.add(formId)
    try {
      // 每次刷新都确认登记，已有卡片点一次即可补登记
      this.registerForm(formId)
      const store = new FormSessionStore(this.context)
      const session: FormSessionSnapshot = this.readSession(store)
      const dimension: number = this.dimensionOf(store, formId)
      const data = await this.loadData(session.token, this.countOf(dimension))
      data.dimension = dimension
      // 请求期间如果 App 退出或换了账号，丢弃这次结果，不写回旧账号的数据
      if (session.token !== '' && this.readSession(store).revision !== session.revision) {
        this.logger.info(`会话已变化，丢弃本次结果：formId=${formId}`)
        return
      }
      await formProvider.updateForm(formId, formBindingData.createFormBindingData(data))
      this.logger.info(`updateForm 成功：formId=${formId}，状态=${data.badge}，dimension=${data.dimension}，目标试卷数=${this.countOf(data.dimension)}，实际试卷数=${data.papers.length}`)
    } catch (error) {
      const err = error as BusinessError
      this.logger.error(`updateForm 失败：formId=${formId}，code=${err.code}，message=${err.message}`)
    } finally {
      this.pending.delete(formId)
    }
  }

  private readSession(store: FormSessionStore): FormSessionSnapshot {
    try {
      return store.read()
    } catch (e) {
      this.logger.warn(`读取共享会话失败：${(e as Error).message}`)
      return new FormSessionSnapshot()
    }
  }

  private dimensionOf(store: FormSessionStore, formId: string): number {
    try {
      return store.getFormDimension(formId)
    } catch (e) {
      this.logger.warn(`读取卡片尺寸失败：${(e as Error).message}`)
      return 0
    }
  }

  /** 按卡片尺寸决定推荐数量：宽度相同的列表卡片，越高显示越多 */
  private countOf(dimension: number): number {
    if (dimension === formInfo.FormDimension.DIMENSION_6_4) {
      return 8
    }
    if (dimension === formInfo.FormDimension.Dimension_4_4) {
      return 5
    }
    // 2*4 显示两套；2*2 只取第一套；没有尺寸记录时按 2 套处理
    return 2
  }

  private async loadData(token: string, count: number): Promise<RecommendCardData> {
    // 卡片提供方运行在独立进程，凭证来自 App 写入的共享会话
    this.logger.info(`共享会话：${token === '' ? '未登录' : '已登录'}`)
    if (token === '') {
      return RecommendCardData.loggedOut()
    }

    // 本进程没有运行 EntryAbility，需要自己为请求提供凭证
    setTokenProvider(() => token)
    const data = new RecommendCardData()
    try {
      const papers: PaperInfo[] = await this.withTimeout(this.paperService.getPapers())
      if (papers.length === 0) {
        data.badge = '暂无试卷'
        data.title = '当前没有可考试卷'
        data.detail = '稍后再来看看'
        return data
      }
      const picked: PaperInfo[] = getRandomPapers(papers, count)
      // 2*2 卡片使用第一套
      const first: PaperInfo = picked[0]
      data.badge = '推荐试卷'
      data.title = first.paperName
      data.detail = `${first.categoryName} · ${first.questionCount}题 · ${first.duration}分钟`
      data.paperId = first.id
      // 2*4 列表卡片使用全部
      data.papers = picked.map((p: PaperInfo) => {
        const item = new CardPaper()
        item.paperId = p.id
        item.title = p.paperName
        item.detail = `${p.categoryName} · ${p.questionCount}题 · ${p.duration}分钟`
        return item
      })
    } catch (e) {
      data.badge = '加载失败'
      data.title = '暂时无法获取推荐试卷'
      data.detail = '请检查网络后点击“换一套”重试'
      this.logger.warn(`试卷请求失败：${(e as Error).message}`)
    }
    return data
  }

  /** 卡片请求的时间预算：超过 REQUEST_BUDGET_MS 仍未返回就按失败处理 */
  private withTimeout(task: Promise<PaperInfo[]>): Promise<PaperInfo[]> {
    let timer: number = -1
    const timeout = new Promise<PaperInfo[]>((_resolve, reject) => {
      timer = setTimeout(() => {
        reject(new Error(`请求超过 ${REQUEST_BUDGET_MS} ms`))
      }, REQUEST_BUDGET_MS)
    })
    return Promise.race([task, timeout]).finally(() => clearTimeout(timer))
  }
}
