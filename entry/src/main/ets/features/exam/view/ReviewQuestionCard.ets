// 逐题回顾·单题卡片（View 层子组件）
//
// 【分层职责（View 层）】
//   零业务判断：选项高亮归属（我的答案 / 正确答案）、答案行文案、解析占位文案
//   全部来自 ReviewViewModel；本组件只负责按归属取色渲染。
//   对错用左边框色带：绿对红错。
import { CommonConstants } from '@zhititong/common'
import { OptionItem } from '@zhititong/common'
import { ReviewQuestionDetail } from '../service/ExamService'
import { ReviewViewModel } from '../viewModel/ReviewViewModel'

// 本卡片专用字号
const FONT_SMALL: number = 12

@ComponentV2
export struct ReviewQuestionCard {
  @Param @Require question: ReviewQuestionDetail
  // 题号取整卷序号（只看错题过滤后仍保留整卷题号）
  @Param @Require number: number
  // 业务判定统一来自 ViewModel（View 只用它取值着色）
  @Param @Require viewModel: ReviewViewModel

  /**
   * 选项文字颜色：先查正确答案（绿），再查我的选择（橙）——双中标落绿
   */
  private optionColor(option: OptionItem): ResourceColor {
    if (this.viewModel.isCorrectOption(option.label, this.question)) {
      return CommonConstants.COLOR_SUCCESS
    }
    if (this.viewModel.isMyAnswer(option.label, this.question)) {
      return CommonConstants.COLOR_WARN
    }
    return CommonConstants.COLOR_TEXT_MAIN
  }

  /**
   * 选项底色：与文字同源的归属判定（正确绿浅底 / 我的选择橙浅底 / 其余维持卡片白底）
   * 仍然只读 ViewModel 的判定方法，View 不做业务判断
   */
  private optionBackground(option: OptionItem): ResourceColor {
    if (this.viewModel.isCorrectOption(option.label, this.question)) {
      return CommonConstants.COLOR_SUCCESS_SOFT
    }
    if (this.viewModel.isMyAnswer(option.label, this.question)) {
      return CommonConstants.COLOR_WARN_SOFT
    }
    return CommonConstants.COLOR_BG_CARD
  }

  /**
   * 选项描边色：与底色同一判定源（参考项目的"浅底 + 同色系加粗描边"双通道表达）
   * 命中项（正确 / 我的答案）走同色系实色，其余走最淡分隔线色；判定仍只读 ViewModel
   */
  private optionBorder(option: OptionItem): ResourceColor {
    if (this.viewModel.isCorrectOption(option.label, this.question)) {
      return CommonConstants.COLOR_SUCCESS
    }
    if (this.viewModel.isMyAnswer(option.label, this.question)) {
      return CommonConstants.COLOR_WARN
    }
    return CommonConstants.COLOR_DIVIDER
  }

  build() {
    Column() {
      // ===== 首行：题号 + 题型标签 =====
      Row() {
        Text(`第 ${this.number} 题`)
          .fontSize(CommonConstants.FONT_CAPTION)
          .fontWeight(FontWeight.Bold)
          .fontColor(CommonConstants.COLOR_TEXT_MAIN)

        Text(this.viewModel.getTypeText(this.question.type))
          .fontSize(FONT_SMALL)
          .fontColor(CommonConstants.COLOR_PRIMARY)
          .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT) // 软底胶囊，不再描边
          .borderRadius(CommonConstants.RADIUS_CHIP)
          .padding({ left: 10, right: 10, top: 3, bottom: 3 })
          .margin({ left: CommonConstants.SPACE_M })
      }
      .width('100%')
      // 题号与题型胶囊垂直居中（不居中时小字号胶囊会往下坠，看着像错位）
      .alignItems(VerticalAlign.Center)

      // ===== 题干 =====
      Text(this.question.content)
        .fontSize(CommonConstants.FONT_BODY)
        .fontColor(CommonConstants.COLOR_TEXT_MAIN)
        .lineHeight(22)
        // 长题干（含英文/长串）按词断行，不再被硬切在行尾
        .wordBreak(WordBreak.BREAK_WORD)
        .width('100%')
        .margin({ top: CommonConstants.SPACE_M })

      // ===== 选项列表（我的答案橙 / 正确答案绿 / 双中标绿） =====
      ForEach(this.question.options, (option: OptionItem) => {
        Row() {
          Text(`${option.label}. ${option.content}`)
            .fontSize(CommonConstants.FONT_BODY)
            .fontColor(this.optionColor(option))
            .lineHeight(22)
            // 选项常常是一整句话，不断行就会溢出卡片右缘
            .wordBreak(WordBreak.BREAK_WORD)
            .width('100%')
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.optionBackground(option))
        .borderWidth(1)
        .borderColor(this.optionBorder(option))
        .borderRadius(CommonConstants.RADIUS_CELL)
        .margin({ top: CommonConstants.SPACE_M })
      }, (option: OptionItem) => `${this.question.questionId}_${option.label}`)

      // ===== 底部：我的答案 / 正确答案（浅底胶囊，红绿各归各位） =====
      Row() {
        Text(`我的答案 ${this.viewModel.getMyAnswerText(this.question)}`)
          .fontSize(FONT_SMALL)
          .fontColor(this.question.isCorrect ? CommonConstants.COLOR_SUCCESS : CommonConstants.COLOR_ERROR)
          .backgroundColor(this.question.isCorrect ? CommonConstants.COLOR_SUCCESS_SOFT : CommonConstants.COLOR_ERROR_SOFT)
          .borderRadius(CommonConstants.RADIUS_CHIP)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        Text(`正确答案 ${this.question.correctAnswer}`)
          .fontSize(FONT_SMALL)
          .fontColor(CommonConstants.COLOR_SUCCESS)
          .backgroundColor(CommonConstants.COLOR_SUCCESS_SOFT)
          .borderRadius(CommonConstants.RADIUS_CHIP)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: CommonConstants.SPACE_L })

      // ===== 解析区（空串显示"暂无解析"占位） =====
      Text(this.viewModel.getAnalysisText(this.question))
        .fontSize(FONT_SMALL)
        .fontColor(CommonConstants.COLOR_TEXT_SUB)
        .width('100%')
        .lineHeight(20)
        .padding(CommonConstants.SPACE_M)
        .backgroundColor(CommonConstants.COLOR_BG_SUBTLE)
        .borderRadius(CommonConstants.RADIUS_CELL)
        .margin({ top: CommonConstants.SPACE_M })
    }
    .width('100%')
    .padding(CommonConstants.SPACE_M)
    .backgroundColor(CommonConstants.COLOR_BG_CARD)
    .borderRadius(CommonConstants.RADIUS_CARD)
    // 对错色带：左边框 4vp，绿对红错（这条是展示语义，保留）
    .borderWidth({ left: 4 })
    .borderColor(this.question.isCorrect ? CommonConstants.COLOR_SUCCESS : CommonConstants.COLOR_ERROR)
    .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
    .alignItems(HorizontalAlign.Start)
  }
}
