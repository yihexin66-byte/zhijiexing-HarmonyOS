import { Want } from '@kit.AbilityKit'
import { AppStorageV2 } from '@kit.ArkUI'
import { Logger } from '@zhititong/common'

const logger: Logger = new Logger('CardEntry')
const KEY_CARD_ENTRY: string = 'card_entry_request'

/** 卡片 router 事件中 params 的约定格式 */
interface CardEntryParams {
  source?: string
  target?: string
  paperId?: string
}

/** 待处理的卡片入口请求：Ability 只负责登记，主页面就绪后消费一次 */
@ObservedV2
export class CardEntryRequest {
  @Trace paperId: string = ''
}

export function getCardEntryRequest(): CardEntryRequest {
  return AppStorageV2.connect(CardEntryRequest, KEY_CARD_ENTRY, () => new CardEntryRequest())!
}

/** 解析卡片 router 事件携带的参数；只有合法的试卷请求才登记，其余按普通启动处理 */
export function receiveCardEntry(want: Want, from: string): void {
  // want.parameters.params 对应卡片 postCardAction() 中的 params，是序列化后的字符串
  const raw = want.parameters?.['params']
  if (typeof raw !== 'string') {
    return
  }
  try {
    const params = JSON.parse(raw) as CardEntryParams
    if (params.source === 'recommendCard' && params.target === 'exam' &&
      typeof params.paperId === 'string' && params.paperId !== '') {
      getCardEntryRequest().paperId = params.paperId
      logger.info(`${from} 登记卡片入口：paperId=${params.paperId}`)
    } else {
      logger.info(`${from} 卡片参数不含试卷，按普通启动处理`)
    }
  } catch (e) {
    logger.warn(`${from} 卡片参数解析失败，按普通启动处理`)
  }
}
