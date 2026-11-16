// 我的证书页（View 层，mine 域内路由页面）
//
// 【分层职责（View 层）】
//   零业务判断：证书数据、状态徽标文案与颜色全部来自 CertificateViewModel；
//   状态枚举翻译（VALID → 有效）是契约坑的 App 侧处置，落在 ViewModel。
import { CommonConstants } from '@zhititong/common'
import { CertificateItem } from '../../exam/service/ExamService'
import { CertificateViewModel } from '../viewModel/CertificateViewModel'

@ComponentV2
export struct CertificatePage {
  @Local viewModel: CertificateViewModel = new CertificateViewModel()

  build() {
    NavDestination() {
      if (this.viewModel.certificates.length === 0) {
        // ===== 空态 =====
        Column() {
          Text(this.viewModel.loading
            ? '加载中...'
            : (this.viewModel.errorMessage !== '' ? this.viewModel.errorMessage : '还没有证书，通过考试后即可获得'))
            .fontSize(CommonConstants.FONT_BODY)
            .fontColor(CommonConstants.COLOR_TEXT_HINT)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        // ===== 证书列表 =====
        List({ space: CommonConstants.SPACE_M }) {
          ForEach(this.viewModel.certificates, (item: CertificateItem) => {
            ListItem() {
              Row({ space: CommonConstants.SPACE_M }) {
                // 左侧图标块（SymbolGlyph，无素材依赖）
                // 取色沿用 ViewModel 的状态色：有效=绿、过期=灰，不再和全站一起蓝
                Column() {
                  SymbolGlyph($r('sys.symbol.medal'))
                    .fontSize(22)
                    .fontColor([this.viewModel.getStatusColor(item.status)])
                }
                .width(44)
                .height(44)
                .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
                .borderRadius(CommonConstants.RADIUS_CELL)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)

                // 中间：证书名 + 编号 + 有效期
                Column() {
                  Text(item.name)
                    .fontSize(CommonConstants.FONT_BODY)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(CommonConstants.COLOR_TEXT_MAIN)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')

                  // 证书编号是长字母数字串：按词断行，避免整串溢出到徽标下面
                  Text(`证书编号 ${item.certificateNo}`)
                    .fontSize(CommonConstants.FONT_CAPTION)
                    .fontColor(CommonConstants.COLOR_TEXT_SUB)
                    .wordBreak(WordBreak.BREAK_WORD)
                    .width('100%')
                    .margin({ top: CommonConstants.SPACE_M })

                  Text(`颁发 ${item.issueDate} · 到期 ${item.expiryDate}`)
                    .fontSize(CommonConstants.FONT_CAPTION)
                    .fontColor(CommonConstants.COLOR_TEXT_SUB)
                    .wordBreak(WordBreak.BREAK_WORD)
                    .width('100%')
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                // 状态徽标：英文枚举进、中文徽标出（文案与颜色仍来自 ViewModel）
                Text(this.viewModel.getStatusText(item.status))
                  .fontSize(CommonConstants.FONT_CAPTION)
                  .fontColor(this.viewModel.getStatusColor(item.status))
                  .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
                  .borderRadius(CommonConstants.RADIUS_CHIP)
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              }
              .width('100%')
              .padding(CommonConstants.SPACE_M)
              .backgroundColor(CommonConstants.COLOR_BG_CARD)
              .borderRadius(CommonConstants.RADIUS_CARD)
              .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
              .alignItems(VerticalAlign.Top)
            }
          }, (item: CertificateItem) => item.id)
        }
        .width('100%')
        .height('100%')
        .padding(CommonConstants.SPACE_M)
      }
    }
    .title('我的证书')
    .backgroundColor(CommonConstants.COLOR_BG_PAGE)
    .onReady(() => {
      this.viewModel.loadCertificates()
    })
  }
}
