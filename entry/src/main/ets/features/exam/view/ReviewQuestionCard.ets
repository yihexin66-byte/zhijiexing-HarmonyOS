// 逐题回顾·单题卡片（View 层子组件）— 实训 8-4 协作卡 F，按设计稿 P09 手机 sm 还原
//
// 【只换外观、不动逻辑】
//   零业务判断不变：选项高亮归属（我的答案 / 正确答案）、题型文案、解析文案
//   全部仍读 ReviewViewModel 的 isCorrectOption / isMyAnswer / getTypeText / getAnalysisText；
//   选项改用 common OptionCard，状态由 reviewOptionState(是否正确选项, 是否我的选项) 推导，
//   multiple 由题型决定（MULTI 多选）。
//   AI 助教入口：工程主线无 AssistantEntry 组件（项目7 功能未在本线），按稿渲染为
//   纯展示虚线圆占位，无点击、无状态、无重建 key 逻辑。
import { OptionCard, OptionState, reviewOptionState, ZtTag, TagTone, Typography } from '@zhititong/common'
import { OptionItem } from '@zhititong/common'
import { ReviewQuestionDetail } from '../service/ExamService'
import { ReviewViewModel } from '../viewModel/ReviewViewModel'

@ComponentV2
export struct ReviewQuestionCard {
  @Param @Require question: ReviewQuestionDetail
  // 题号取整卷序号（只看错题过滤后仍保留整卷题号）
  @Param @Require number: number
  // 业务判定统一来自 ViewModel（View 只用它取值渲染）
  @Param @Require viewModel: ReviewViewModel

  /**
   * 选项回顾态：仍只读 ViewModel 的两个归属判定，映射交给 common 纯函数 reviewOptionState
   */
  private optionState(option: OptionItem): OptionState {
    return reviewOptionState(
      this.viewModel.isCorrectOption(option.label, this.question),
      this.viewModel.isMyAnswer(option.label, this.question))
  }

  build() {
    Column({ space: 12 }) {
      // ===== 首行：题号 + 题型标签 + 对错标签 + AI 占位 =====
      Row({ space: 8 }) {
        Text(`第 ${this.number} 题`)
          .fontSize(Typography.TITLE_2)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        ZtTag({ text: this.viewModel.getTypeText(this.question.type), tone: TagTone.BLUE })

        Blank()

        ZtTag({
          text: this.question.isCorrect ? '答对' : '答错',
          tone: this.question.isCorrect ? TagTone.GREEN : TagTone.RED
        })

        // AI 助教纯展示占位（工程无 AssistantEntry）
        Text('AI')
          .fontSize(Typography.CAPTION)
          .fontColor($r('app.color.brand_primary'))
          .textAlign(TextAlign.Center)
          .width(36)
          .height(36)
          .borderRadius(18)
          .border({ width: 1, color: $r('app.color.brand_primary'), style: BorderStyle.Dashed })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // ===== 题干 =====
      Text(this.question.content)
        .fontSize(Typography.BODY_STEM)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .lineHeight(24)
        // 长题干（含英文/长串）按词断行，不再被硬切在行尾
        .wordBreak(WordBreak.BREAK_WORD)
        .width('100%')

      // ===== 选项列表：common OptionCard，multiple 由题型决定 =====
      ForEach(this.question.options, (option: OptionItem) => {
        OptionCard({
          label: option.label,
          content: option.content,
          multiple: this.question.type === 'MULTI',
          state: this.optionState(option)
        })
          .margin({ top: 8 })
      }, (option: OptionItem) => `${this.question.questionId}_${option.label}`)

      // ===== 解析区（空串显示"暂无解析"占位，文案仍来自 ViewModel） =====
      Column({ space: 6 }) {
        Text('解析')
          .fontSize(Typography.CAPTION)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.brand_primary'))
        Text(this.viewModel.getAnalysisText(this.question))
          .fontSize(Typography.BODY_SMALL)
          .fontColor($r('app.color.text_secondary'))
          .lineHeight(20)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(12)
      .backgroundColor($r('app.color.bg_secondary'))
      .borderRadius($r('app.float.radius_md'))
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius($r('app.float.radius_card'))
  }
}
