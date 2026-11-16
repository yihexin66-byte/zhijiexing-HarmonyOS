import { Typography } from '../theme/Typography'
import { ZtTag, TagTone } from './ZtTag'

/**
 * 证书卡（实训 8-3 协作卡 C）
 * valid=false 即已过期。头行：奖励图标 + 姓名 + 状态小标签（复用 ZtTag）；
 * 下方两行说明：证书编号 / 签发与到期日期。
 */
@ComponentV2
export struct CertificateCard {
  @Param name: string = ''
  @Param certNo: string = ''
  @Param issueDate: string = ''
  @Param expireDate: string = ''
  @Param valid: boolean = true

  build() {
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        Image($r('app.media.ic_award'))
          .width(28)
          .height(28)
          .fillColor(this.valid
            ? $r('app.color.brand_primary') : $r('app.color.text_tertiary'))
        Text(this.name)
          .fontSize(Typography.TITLE_2)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        ZtTag({
          text: this.valid ? '有效' : '已过期',
          tone: this.valid ? TagTone.GREEN : TagTone.GRAY
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(`证书编号 ${this.certNo}`)
        .fontSize(Typography.CAPTION)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
      Text(`签发 ${this.issueDate} · 到期 ${this.expireDate}`)
        .fontSize(Typography.CAPTION)
        .fontColor($r('app.color.text_tertiary'))
        .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_md'))
    .border({
      width: 1,
      color: this.valid ? $r('app.color.line_divider') : $r('app.color.bg_secondary')
    })
  }
}
