import { AppStorageV2 } from '@kit.ArkUI'
import { PreferencesUtil } from '../utils/PreferencesUtil'
import { StateKeys } from '../constants/StateKeys'
import { SessionUser, SessionUserData } from './SessionUser'
import { Logger } from '../log/Logger'
import { FormSessionStore } from './FormSessionStore'

const logger: Logger = new Logger('SessionManager')

/**
 * 登录态生命周期管理者：一个类同时驾驭两种状态工具
 *   - token 走 Preferences（凭证，重启还在）+ 内存缓存（拦截器零 IO 高频读）
 *   - "当前用户是谁"走 AppStorageV2（运行态 UI 状态，页面响应式消费）
 */
export class SessionManager {
  private static readonly PREF_NAME: string = 'user_session'
  private static readonly KEY_TOKEN: string = 'token'
  private static readonly KEY_USER: string = 'user_info'

  /** token 内存缓存：TokenInterceptor 每次请求都读，必须零 IO */
  private static cachedToken: string = ''

  /** 与卡片提供方共享的会话存储；未绑定时（如单元测试）不写入 */
  private static formSession?: FormSessionStore

  /** 会话变化监听：由产品层注册，用于通知桌面卡片 */
  private static sessionListener?: (loggedIn: boolean) => void

  /** 在 loadFromDisk 之后调用：绑定共享会话，并把当前登录态同步给卡片提供方 */
  static bindFormSession(store: FormSessionStore): void {
    SessionManager.formSession = store
    try {
      // 只有不一致时才写入，避免每次启动都更换会话版本
      if (store.read().token !== SessionManager.cachedToken) {
        store.write(SessionManager.cachedToken)
      }
      logger.info(`共享会话已同步：${SessionManager.cachedToken === '' ? '未登录' : '已登录'}`)
    } catch (e) {
      logger.warn(`共享会话同步失败：${(e as Error).message}`)
    }
  }

  /** 注册会话变化监听（产品层用于把状态推给桌面卡片，common 不反向依赖 products） */
  static setSessionListener(listener: (loggedIn: boolean) => void): void {
    SessionManager.sessionListener = listener
  }

  /** 写入共享会话；失败只记日志，不影响 App 自身的登录与退出 */
  private static syncFormSession(token: string): void {
    if (SessionManager.formSession === undefined) {
      return
    }
    try {
      SessionManager.formSession.write(token)
      logger.info(`共享会话已写入：${token === '' ? '已清空' : '已登录'}`)
      if (SessionManager.sessionListener !== undefined) {
        SessionManager.sessionListener(token !== '')
      }
    } catch (e) {
      logger.warn(`共享会话写入失败：${(e as Error).message}`)
    }
  }

  /** 运行态用户（AppStorageV2 全局单例；UI 侧也用同一行 connect 消费） */
  static getUser(): SessionUser {
    return AppStorageV2.connect(SessionUser, StateKeys.SESSION_USER, () => new SessionUser())!
  }

  /** 同步取 token（供 TokenInterceptor 高频调用） */
  static getToken(): string {
    return SessionManager.cachedToken
  }

  /** 是否处于已登录态（内存缓存判定，零 IO） */
  static isLoggedIn(): boolean {
    return SessionManager.cachedToken !== ''
  }

  /** 应用启动时调用一次：把上次会话从磁盘恢复到内存与运行态 */
  static loadFromDisk(): void {
    SessionManager.cachedToken = PreferencesUtil.getString(
      SessionManager.PREF_NAME, SessionManager.KEY_TOKEN, '')
    const userJson: string = PreferencesUtil.getString(
      SessionManager.PREF_NAME, SessionManager.KEY_USER, '')
    if (SessionManager.cachedToken === '' || userJson === '') {
      return
    }
    try {
      const saved = JSON.parse(userJson) as SessionUserData
      const user = SessionManager.getUser()
      user.id = saved.id
      user.username = saved.username
      user.role = saved.role
      user.displayName = saved.displayName !== undefined && saved.displayName !== '' ? saved.displayName : saved.username
      user.avatarPath = saved.avatarPath ?? ''
      user.loggedIn = true
      logger.info(`已恢复上次会话：${saved.username}`)
    } catch (e) {
      logger.warn('本地会话数据解析失败，按未登录处理')
    }
  }

  /** 登录成功时调用：token 入 Preferences（凭证），用户信息进运行态并落盘 */
  static async save(token: string, data: SessionUserData): Promise<void> {
    SessionManager.cachedToken = token
    const user = SessionManager.getUser()
    user.id = data.id
    user.username = data.username
    user.role = data.role
    user.displayName = data.displayName !== undefined && data.displayName !== '' ? data.displayName : data.username
    user.avatarPath = data.avatarPath ?? ''
    user.loggedIn = true
    await PreferencesUtil.putString(
      SessionManager.PREF_NAME, SessionManager.KEY_TOKEN, token)
    await PreferencesUtil.putString(
      SessionManager.PREF_NAME, SessionManager.KEY_USER, JSON.stringify(data))
    SessionManager.syncFormSession(token)
  }

  /** 保存当前用户的昵称资料（本地展示名，不改变登录账号） */
  static async updateDisplayName(displayName: string): Promise<void> {
    const user = SessionManager.getUser()
    const trimmed: string = displayName.trim()
    if (trimmed === '') {
      return
    }
    user.displayName = trimmed
    await SessionManager.persistProfile()
  }

  /** 保存头像沙箱路径，跟随当前会话落盘 */
  static async updateAvatar(path: string): Promise<void> {
    SessionManager.getUser().avatarPath = path
    await SessionManager.persistProfile()
  }

  private static async persistProfile(): Promise<void> {
    const user = SessionManager.getUser()
    const data: SessionUserData = {
      id: user.id,
      username: user.username,
      role: user.role,
      displayName: user.displayName,
      avatarPath: user.avatarPath
    }
    await PreferencesUtil.putString(
      SessionManager.PREF_NAME, SessionManager.KEY_USER, JSON.stringify(data))
  }

  /** 登出：内存与运行态立即清空，磁盘异步清理（失败仅记日志，不阻塞 UI） */
  static logout(): void {
    SessionManager.cachedToken = ''
    const user = SessionManager.getUser()
    user.id = ''
    user.username = ''
    user.role = ''
    user.displayName = ''
    user.avatarPath = ''
    user.loggedIn = false
    SessionManager.syncFormSession('')
    PreferencesUtil.clear(SessionManager.PREF_NAME)
      .catch((e: Error) => logger.warn(`登出清盘失败：${e.message}`))
  }
}
