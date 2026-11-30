import { common } from '@kit.AbilityKit'
import { formBindingData, formProvider } from '@kit.FormKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { FormSessionStore, Logger } from '@zhititong/common'
import { RecommendCardData } from './RecommendCardData'

const logger: Logger = new Logger('RecommendCardSync')

/** App 登录或退出后，把新的会话状态推送给桌面上已登记的全部推荐卡片 */
export function pushSessionState(context: common.Context, loggedIn: boolean): void {
  const store = new FormSessionStore(context)
  let formIds: string[] = []
  try {
    formIds = store.getFormIds()
  } catch (e) {
    logger.warn(`读取卡片实例记录失败：${(e as Error).message}`)
    return
  }
  logger.info(`App 推送会话状态：${loggedIn ? '已登录' : '未登录'}，卡片数=${formIds.length}`)
  for (const formId of formIds) {
    const data = loggedIn ? RecommendCardData.loggedIn() : RecommendCardData.loggedOut()
    // 带上卡片尺寸，列表卡片据此保持原有的背景与布局
    try {
      data.dimension = store.getFormDimension(formId)
    } catch (e) {
      logger.warn(`读取卡片尺寸失败：${(e as Error).message}`)
    }
    formProvider.updateForm(formId, formBindingData.createFormBindingData(data))
      .then(() => {
        logger.info(`App 推送成功：formId=${formId}，状态=${data.badge}`)
      })
      .catch((error: BusinessError) => {
        logger.warn(`App 推送失败：formId=${formId}，code=${error.code}，message=${error.message}`)
      })
  }
}
