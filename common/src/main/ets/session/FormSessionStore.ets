import { common } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'
import { util } from '@kit.ArkTS'
import { Logger } from '../log/Logger'

const logger: Logger = new Logger('FormSessionStore')

/** 提供方读取的会话快照，不发送给卡片界面 */
export class FormSessionSnapshot {
  token: string = ''
  revision: string = ''
}

/** App 写入、卡片提供方读取的跨进程会话存储（首选项 GSKV 模式） */
export class FormSessionStore {
  // 会话与卡片实例分成两个文件：每个文件只有一个进程写，另一个进程只读
  // 实测：两个进程同时写同一个 GSKV 文件时，读方会间歇性读到空值（见验收记录 9-2）
  private static readonly STORE_SESSION: string = 'form_session'
  private static readonly STORE_FORM_IDS: string = 'form_ids'
  private static readonly KEY_SESSION: string = 'session'
  private static readonly KEY_FORM_IDS: string = 'form_ids'
  private static readonly KEY_FORM_DIMS: string = 'form_dims'
  private context: common.Context

  constructor(context: common.Context) {
    // 应用级上下文：App 与卡片提供方才会定位到同一个数据文件
    this.context = context.getApplicationContext()
  }

  private open(storeName: string): preferences.Preferences {
    if (!preferences.isStorageTypeSupported(preferences.StorageType.GSKV)) {
      throw new Error('当前设备不支持首选项 GSKV 存储模式')
    }
    const options: preferences.Options = {
      name: storeName,
      storageType: preferences.StorageType.GSKV
    }
    return preferences.getPreferencesSync(this.context, options)
  }

  /** 每次都从存储中读取，不在内存里缓存凭证 */
  read(): FormSessionSnapshot {
    const snapshot = new FormSessionSnapshot()
    const text = this.open(FormSessionStore.STORE_SESSION).getSync(FormSessionStore.KEY_SESSION, '') as string
    if (text === '') {
      return snapshot
    }
    try {
      const saved = JSON.parse(text) as FormSessionSnapshot
      snapshot.token = saved.token
      snapshot.revision = saved.revision
    } catch (e) {
      logger.warn('共享会话数据解析失败，按未登录处理')
    }
    return snapshot
  }

  /** 凭证与版本打包成一个值，一次写入，读取方不会看到只更新一半的状态 */
  write(token: string): void {
    const data = new FormSessionSnapshot()
    data.token = token
    data.revision = util.generateRandomUUID()
    // GSKV 模式下写入即实时持久化，不需要调用 flush
    this.open(FormSessionStore.STORE_SESSION).putSync(FormSessionStore.KEY_SESSION, JSON.stringify(data))
  }

  /** 退出时清空凭证，同时产生新的会话版本 */
  clear(): void {
    this.write('')
  }

  /** 桌面上现有卡片的实例标识，由卡片提供方登记、App 读取 */
  getFormIds(): string[] {
    const text = this.open(FormSessionStore.STORE_FORM_IDS).getSync(FormSessionStore.KEY_FORM_IDS, '[]') as string
    try {
      return JSON.parse(text) as string[]
    } catch (e) {
      logger.warn('卡片实例记录解析失败，按空记录处理')
      return []
    }
  }

  addFormId(formId: string): void {
    const ids = this.getFormIds()
    if (!ids.includes(formId)) {
      ids.push(formId)
      this.open(FormSessionStore.STORE_FORM_IDS).putSync(FormSessionStore.KEY_FORM_IDS, JSON.stringify(ids))
    }
  }

  removeFormId(formId: string): void {
    const ids = this.getFormIds().filter((id: string) => id !== formId)
    this.open(FormSessionStore.STORE_FORM_IDS).putSync(FormSessionStore.KEY_FORM_IDS, JSON.stringify(ids))
    // 同时清除这张卡片的尺寸记录
    const dims = this.readDims()
    const rest: Record<string, number> = {}
    Object.keys(dims).forEach((id: string) => {
      if (id !== formId) {
        rest[id] = dims[id]
      }
    })
    this.open(FormSessionStore.STORE_FORM_IDS).putSync(FormSessionStore.KEY_FORM_DIMS, JSON.stringify(rest))
  }

  /** 记录卡片尺寸（formInfo.FormDimension 的值），添加卡片时由提供方写入 */
  setFormDimension(formId: string, dimension: number): void {
    const dims = this.readDims()
    dims[formId] = dimension
    this.open(FormSessionStore.STORE_FORM_IDS).putSync(FormSessionStore.KEY_FORM_DIMS, JSON.stringify(dims))
  }

  /** 读取卡片尺寸；没有记录时返回 0 */
  getFormDimension(formId: string): number {
    const value = this.readDims()[formId]
    return value === undefined ? 0 : value
  }

  private readDims(): Record<string, number> {
    const text = this.open(FormSessionStore.STORE_FORM_IDS).getSync(FormSessionStore.KEY_FORM_DIMS, '{}') as string
    try {
      return JSON.parse(text) as Record<string, number>
    } catch (e) {
      logger.warn('卡片尺寸记录解析失败，按空记录处理')
      return {}
    }
  }
}
