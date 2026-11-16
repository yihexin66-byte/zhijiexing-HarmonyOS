import { Typography } from '../theme/Typography'

/** 答题卡格子六种状态（对应 Figma「答题卡格子」集变体） */
export enum CellState {
  UNANSWERED = 0, // 未答：白底灰描边
  ANSWERED = 1,   // 已答：浅绿底
  FLAGGED = 2,    // 存疑：浅橙底 + 角旗
  CURRENT = 3,    // 当前：白底主色描边
  CORRECT = 4,    // 答对：浅绿底 + 角勾
  WRONG = 5       // 答错：浅红底 + 角叉
}

/**
 * 答题卡格子（实训 8-3 协作卡 B）
 * 读稿：44×44 固定、圆角 12；未答 bg_card + line/divider 1；已答/答对 success-soft；
 * 存疑 warning-soft + warning 字 + 右下旗标；当前 bg_card + brand/primary 描边 2；
 * 答错 error-soft + error 字 + 右下叉。
 */
@ComponentV2
export struct AnswerCardCell {
  @Param index: number = 1
  @Param state: CellState = CellState.UNANSWERED
  @Event onTap: () => void = () => {}

  private bgColor(): ResourceColor {
    switch (this.state) {
      case CellState.ANSWERED:
      case CellState.CORRECT: return $r('app.color.status_success_soft')
      case CellState.FLAGGED: return $r('app.color.status_warning_soft')
      case CellState.WRONG: return $r('app.color.status_error_soft')
      default: return $r('app.color.bg_card')
    }
  }

  private fgColor(): ResourceColor {
    switch (this.state) {
      case CellState.ANSWERED:
      case CellState.CORRECT: return $r('app.color.status_success')
      case CellState.FLAGGED: return $r('app.color.status_warning')
      case CellState.WRONG: return $r('app.color.status_error')
      case CellState.CURRENT: return $r('app.color.brand_primary')
      default: return $r('app.color.text_secondary')
    }
  }

  private markIcon(): Resource | undefined {
    switch (this.state) {
      case CellState.ANSWERED: return $r('app.media.ic_check')
      case CellState.FLAGGED: return $r('app.media.ic_flag')
      case CellState.CORRECT: return $r('app.media.ic_check_bold')
      case CellState.WRONG: return $r('app.media.ic_close_bold')
      default: return undefined
    }
  }

  build() {
    // 数字居中；角旗/角勾/角叉才贴右下角（8-4 走查修复：此前 Stack 全局 BottomEnd 把数字也推到角上）
    Stack({ alignContent: Alignment.Center }) {
      Text(`${this.index}`)
        .fontSize(Typography.BODY)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.fgColor())
        .textAlign(TextAlign.Center)
      if (this.markIcon() !== undefined) {
        Stack({ alignContent: Alignment.BottomEnd }) {
          Image(this.markIcon())
            .width(10)
            .height(10)
            .fillColor(this.fgColor())
            .margin({ right: 3, bottom: 3 })
        }
        .width(44)
        .height(44)
      }
    }
    .width(44)
    .height(44)
    .backgroundColor(this.bgColor())
    .borderRadius($r('app.float.radius_md'))
    .border({
      width: this.state === CellState.CURRENT ? 2 : (this.state === CellState.UNANSWERED ? 1 : 0),
      color: this.state === CellState.CURRENT ? $r('app.color.brand_primary') : $r('app.color.line_divider')
    })
    .onClick(() => {
      this.onTap()
    })
  }
}
