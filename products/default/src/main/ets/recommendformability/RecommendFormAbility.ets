import { Want } from '@kit.AbilityKit'
import { FormExtensionAbility, formBindingData, formProvider } from '@kit.FormKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { Logger } from '@zhititong/common'

// 提供给卡片的数据，字段名将与卡片界面的变量对应
class RecommendCardData {
  title: string = '智题通 · 推荐试卷'
  detail: string = '点击下方按钮，验证卡片数据更新'
  badge: string = '示例数据'
}

export default class RecommendFormAbility extends FormExtensionAbility {
  private logger: Logger = new Logger('RecommendForm')

  onAddForm(_want: Want): formBindingData.FormBindingData {
    this.logger.info('onAddForm：返回初始数据')
    return formBindingData.createFormBindingData(new RecommendCardData())
  }

  onFormEvent(formId: string, _message: string): void {
    // 本实训只有一个消息按钮，收到消息后执行示例刷新
    this.logger.info(`onFormEvent：formId=${formId}`)

    const data = new RecommendCardData()
    data.title = '卡片数据已更新'
    data.detail = '提供方已把新数据推送到这张卡片'
    data.badge = `标记 ${Date.now().toString().slice(-6)}`

    formProvider.updateForm(formId, formBindingData.createFormBindingData(data))
      .then(() => {
        this.logger.info(`updateForm 成功：formId=${formId}`)
      })
      .catch((error: BusinessError) => {
        this.logger.error(`updateForm 失败：formId=${formId}，code=${error.code}，message=${error.message}`)
      })
  }

  onRemoveForm(formId: string): void {
    this.logger.info(`onRemoveForm：formId=${formId}`)
  }
}