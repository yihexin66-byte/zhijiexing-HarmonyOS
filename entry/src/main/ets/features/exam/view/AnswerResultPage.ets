// 答题结果页（View 层）：结果卡 + 证书提示条 + 答题卡 + 底部按钮组
//
// 【分层职责（View 层）】
//   零业务判断：结果数据、得分颜色、通过标签、说明行文案、答题卡格子颜色
//   全部来自 ResultViewModel，View 只取值渲染（无三元业务判断）；
//   导航留在本层："重新刷题" pop 弹回答题页。
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { AnswerItem } from '@zhititong/common'
import { AnswerCell } from './AnswerCell'
import { ResultViewModel } from '../viewModel/ResultViewModel'

// 本页专用字号：大号得分 48、说明行 12（任务指定，常量库暂无对应档位）
const FONT_SCORE: number = 48
const FONT_SMALL: number = 12

@ComponentV2
export struct AnswerResultPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: ResultViewModel = new ResultViewModel()

  // 本场场次号（onReady 取参后留存，供"查看逐题解析"带参跳转）
  @Local attemptId: string = ''

  build() {
    NavDestination() {
      Column() {
        // ========== 上方内容区（占满剩余空间，把按钮压到底部） ==========
        Column({ space: CommonConstants.SPACE_L }) {
          // ----- 结果卡：得分（左）+ 通过标签（右）+ 及格线/用时/交卷方式 + 分割线 + 切屏说明 -----
          Column() {
            Row() {
              // 得分与"分"字底部对齐
              Row({ space: 4 }) {
                Text(`${this.viewModel.result.score}`)
                  .fontSize(FONT_SCORE)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.viewModel.getScoreColor())

                Text('分')
                  .fontSize(CommonConstants.FONT_CAPTION)
                  .fontColor(CommonConstants.COLOR_TEXT_HINT)
              }
              .alignItems(VerticalAlign.Bottom)

              Blank()

              // 通过标签：中性浅底 + 同色系描边与文字（底色/描边/文字三样都由 ViewModel 给色，View 不判通过与否）
              Text(this.viewModel.getPassedLabel())
                .fontSize(CommonConstants.FONT_CAPTION)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.viewModel.getScoreColor())
                .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
                .borderWidth(1)
                .borderColor(this.viewModel.getPassedBorderColor())
                .borderRadius(CommonConstants.RADIUS_CHIP)
                .padding({ left: 12, right: 12, top: 4, bottom: 4 })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Text(this.viewModel.getSummaryText())
              .fontSize(FONT_SMALL)
              .fontColor(CommonConstants.COLOR_TEXT_SUB)
              .width('100%')
              .margin({ top: CommonConstants.SPACE_M })

            // 1vp 分割线：把"成绩"与"行为记录"分开（纯装饰，无逻辑）
            Divider()
              .color(CommonConstants.COLOR_DIVIDER)
              .strokeWidth(1)
              .margin({ top: CommonConstants.SPACE_M })

            // 切后台防作弊：本场切出次数（交卷时定格，文案由 ViewModel 派生）
            Row({ space: 6 }) {
              SymbolGlyph($r('sys.symbol.exclamationmark_circle'))
                .fontSize(16)
                .fontColor([CommonConstants.COLOR_WARN])

              Text(this.viewModel.getSwitchCountText())
                .fontSize(FONT_SMALL)
                .fontColor(CommonConstants.COLOR_TEXT_SUB)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .margin({ top: CommonConstants.SPACE_M })
          }
          .width('100%')
          .backgroundColor(CommonConstants.COLOR_BG_CARD)
          .borderRadius(CommonConstants.RADIUS_CARD)
          .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
          .padding(CommonConstants.SPACE_L)
          .alignItems(HorizontalAlign.Start)

          // ----- 证书提示条：仅通过时显示（静态占位） -----
          if (this.viewModel.showCertificate()) {
            Row({ space: 8 }) {
              SymbolGlyph($r('sys.symbol.medal'))
                .fontSize(20)
                .fontColor([CommonConstants.COLOR_SUCCESS])

              Text('已生成电子证书，可在个人中心查看')
                .fontSize(CommonConstants.FONT_CAPTION)
                .fontColor(CommonConstants.COLOR_SUCCESS)
                .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .backgroundColor(CommonConstants.COLOR_SUCCESS_SOFT)
            .borderRadius(CommonConstants.RADIUS_CELL)
            .padding(CommonConstants.SPACE_M)
          }

          // ----- 答题卡区：标题 + 六列格子 -----
          Column({ space: CommonConstants.SPACE_M }) {
            Row() {
              Text('答题卡')
                .fontSize(CommonConstants.FONT_SUBTITLE)
                .fontWeight(FontWeight.Bold)
                .fontColor(CommonConstants.COLOR_TEXT_MAIN)

              Blank()

              // 题量说明：直接取答题卡数组长度，不引入新判断
              Text(`共 ${this.viewModel.result.answers.length} 题`)
                .fontSize(CommonConstants.FONT_CAPTION)
                .fontColor(CommonConstants.COLOR_TEXT_HINT)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            // 六列一行，行数随题量伸缩（真实卷 35 题 = 6 行，不能写死单行高）
            Grid() {
              ForEach(this.viewModel.result.answers, (answer: AnswerItem, index: number) => {
                GridItem() {
                  AnswerCell({
                    index: index,
                    color: this.viewModel.getCellColor(answer)
                  })
                }
              }, (answer: AnswerItem) => answer.questionId)
            }
            .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr')
            .width('100%')
            .height(this.viewModel.getCardGridHeight())
          }
          .width('100%')
          .backgroundColor(CommonConstants.COLOR_BG_CARD)
          .borderRadius(CommonConstants.RADIUS_CARD)
          .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
          .padding(CommonConstants.SPACE_M)
        }
        .width('100%')
        .layoutWeight(1)

        // ========== 底部按钮组行 ==========
        Row({ space: CommonConstants.SPACE_M }) {
          // 查看逐题解析：带场次号 push 到根栈回顾页
          // iOS 次级按钮：中性浅底、不描边、主色文字
          Button('查看逐题解析')
            .type(ButtonType.Capsule)
            .layoutWeight(1)
            .height(CommonConstants.BTN_HEIGHT)
            .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
            .fontColor(CommonConstants.COLOR_PRIMARY)
            .fontSize(CommonConstants.FONT_BODY)
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              // 导航留在 View 层：携带本场场次号进入逐题回顾
              this.pageStack.pushPathByName(RouteConstants.REVIEW, this.attemptId)
            })

          // 重新刷题：渐变主按钮（蓝→靛对角渐变胶囊 + 冷色辉光）
          Button('重新刷题')
            .type(ButtonType.Capsule)
            .layoutWeight(1)
            .height(CommonConstants.BTN_HEIGHT)
            .fontSize(CommonConstants.FONT_BODY)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_on_primary'))
            .linearGradient({
              angle: 135,
              colors: [[CommonConstants.GRADIENT_START, 0], [CommonConstants.GRADIENT_END, 1]]
            })
            .shadow({ radius: 16, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 6 })
            .onClick(() => {
              // 导航留在 View 层：弹出结果页，回到答题页重新作答
              // （按记录跳转的完整逻辑项目 6 接入数据后实现）
              this.pageStack.pop()
            })
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor(CommonConstants.COLOR_BG_PAGE)
      .padding(CommonConstants.SPACE_M)
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      // onReady 取路由参数（交卷时点灯传下来的场次号），按场次号拉真实判分与答题卡
      // SDK 中 NavPathInfo.param 声明为 unknown（ArkTS 禁止 unknown 类型），故按契约强转为 string
      const attemptId = context.pathInfo?.param as string
      this.attemptId = attemptId === undefined ? '' : attemptId
      this.viewModel.loadResult(this.attemptId)
    })
  }
}
