// 我的证书页（View 层，mine 域内路由页面）— 实训 8-4 协作卡 B，按设计稿 P12 手机 sm 还原
//
// 【只换外观、不动逻辑】
//   零业务判断不变：证书数据来自 CertificateViewModel；
//   valid 由证书状态 VALID 判断（协作卡 B 要求，状态枚举值本身仍取自后端契约）；
//   onReady 里 loadCertificates 的加载时机不变；返回沿用系统 pop（改为 TitleBar 触发同一栈操作）。
//   元素一律使用 common 组件：TitleBar（返回态）、CertificateCard、EmptyState。
import { TitleBar, CertificateCard, EmptyState, EmptyKind, Typography } from '@zhititong/common'
import { CertificateItem } from '../../exam/service/ExamService'
import { CertificateViewModel } from '../viewModel/CertificateViewModel'

@ComponentV2
export struct CertificatePage {
  @Local viewModel: CertificateViewModel = new CertificateViewModel()

  // onReady 拿到的路由上下文：TitleBar 返回用它的栈 pop，等价于原系统标题栏返回
  private navCtx: NavDestinationContext | undefined = undefined

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '我的证书',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })

        if (this.viewModel.certificates.length === 0 && this.viewModel.errorMessage !== '') {
          // ===== 加载失败：EmptyState LOAD_FAILED，重试调页面原来的加载方法 =====
          Column() {
            EmptyState({
              kind: EmptyKind.LOAD_FAILED,
              onRetry: () => {
                this.viewModel.loadCertificates()
              }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.certificates.length === 0) {
          // ===== 空态 / 加载中 =====
          Column() {
            EmptyState({
              kind: this.viewModel.loading ? EmptyKind.LOADING : EmptyKind.NO_CERT,
              message: this.viewModel.loading ? '' : '还没有证书，通过考试后即可获得'
            })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          // ===== 证书列表 =====
          Text(`共 ${this.viewModel.certificates.length} 张证书，考试通过后自动颁发`)
            .fontSize(Typography.scaled(Typography.BODY_SMALL, 0))
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
            .padding({ left: 16, right: 16, top: 4 })

          List({ space: 16 }) {
            ForEach(this.viewModel.certificates, (item: CertificateItem) => {
              ListItem() {
                CertificateCard({
                  name: item.name,
                  certNo: item.certificateNo,
                  issueDate: item.issueDate,
                  expireDate: item.expiryDate,
                  valid: item.status === 'VALID'
                })
              }
            }, (item: CertificateItem) => item.id)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .padding({ left: 16, right: 16, top: 12, bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.bg_page'))
    .onReady((ctx: NavDestinationContext) => {
      this.navCtx = ctx
      this.viewModel.loadCertificates()
    })
  }
}
