/**
 * 选项卡组件（实训 8-3）
 * 对应设计稿「02 组件库 / 选项」组件集：
 * 变体属性 题型(单选/多选) → multiple 参数；状态(未选/已选/正确答案/错选/对选) → state 参数。
 * 状态互斥，故用枚举而非多个布尔值。
 */
import { Typography } from '../theme/Typography'

/** 选项状态，与设计稿「状态」变体属性一一对应 */
export enum OptionState {
  NORMAL = 0,     // 未选
  SELECTED = 1,   // 已选
  CORRECT = 2,    // 正确答案（回顾时未选中的正确项）
  WRONG = 3,      // 错选（选了但不对）
  RIGHT = 4       // 对选（选了且正确）
}

/**
 * 由「是否为正确项 / 是否为我的作答」推导回顾态（纯函数，配单元测试）。
 * 两者同真 → 对选；仅正确项 → 正确答案；仅我的作答 → 错选；否则 → 未选。
 */
export function reviewOptionState(isCorrectOption: boolean, isMyOption: boolean): OptionState {
  if (isCorrectOption && isMyOption) {
    return OptionState.RIGHT
  }
  if (isCorrectOption) {
    return OptionState.CORRECT
  }
  if (isMyOption) {
    return OptionState.WRONG
  }
  return OptionState.NORMAL
}

@ComponentV2
export struct OptionCard {
  /** 标号文字（A/B/C/D），仅未选态显示 */
  @Param label: string = 'A'
  /** 选项正文 */
  @Param content: string = ''
  /** 题型：true=多选（标号方角 6），false=单选（标号圆形 14） */
  @Param multiple: boolean = false
  /** 五态之一 */
  @Param state: OptionState = OptionState.NORMAL
  /** 字号偏移，叠加到正文/说明令牌上（设置页字号五档） */
  @Param fontOffset: number = 0
  /** 点击回调，由父组件决定选中逻辑 */
  @Event onTap: () => void = () => {}

  /** 强调色：正确系绿、错误系红，其余品牌蓝 */
  private accentColor(): ResourceColor {
    if (this.state === OptionState.CORRECT || this.state === OptionState.RIGHT) {
      return $r('app.color.status_success')
    }
    if (this.state === OptionState.WRONG) {
      return $r('app.color.status_error')
    }
    return $r('app.color.brand_primary')
  }

  /** 卡片底色：未选白卡，已选品牌浅底，错选/正确浅底 */
  private backgroundColorOf(): ResourceColor {
    if (this.state === OptionState.NORMAL) {
      return $r('app.color.bg_card')
    }
    if (this.state === OptionState.SELECTED) {
      return $r('app.color.brand_primary_soft')
    }
    if (this.state === OptionState.WRONG) {
      return $r('app.color.status_error_soft')
    }
    return $r('app.color.status_success_soft')
  }

  /** 回顾态右侧提示文字 */
  private hintText(): string {
    if (this.state === OptionState.CORRECT) {
      return '正确答案'
    }
    if (this.state === OptionState.WRONG) {
      return '我的答案'
    }
    if (this.state === OptionState.RIGHT) {
      return '我的答案 · 正确'
    }
    return ''
  }

  /** 标号徽标：28×28；未选为描边空心，反馈态为实底 + 勾/叉图标 */
  @Builder
  badge() {
    Stack() {
      if (this.state === OptionState.CORRECT || this.state === OptionState.RIGHT) {
        Image($r('app.media.ic_check_bold'))
          .width(18)
          .height(18)
          .fillColor($r('app.color.text_on_primary'))
      } else if (this.state === OptionState.WRONG) {
        Image($r('app.media.ic_close_bold'))
          .width(18)
          .height(18)
          .fillColor($r('app.color.text_on_primary'))
      } else {
        Text(this.label)
          .fontSize(Typography.CAPTION + this.fontOffset)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.state === OptionState.NORMAL
            ? $r('app.color.text_secondary')
            : $r('app.color.text_on_primary'))
      }
    }
    .width(28)
    .height(28)
    .borderRadius(this.multiple ? 6 : 14)
    .backgroundColor(this.state === OptionState.NORMAL ? Color.Transparent : this.accentColor())
    .border({
      width: this.state === OptionState.NORMAL ? 1.2 : 0,
      color: $r('app.color.text_tertiary')
    })
  }

  build() {
    Row({ space: 12 }) {
      this.badge()
      Text(this.content)
        .fontSize(Typography.BODY + this.fontOffset)
        .lineHeight((Typography.BODY + this.fontOffset) * 1.5)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      if (this.hintText() !== '') {
        Text(this.hintText())
          .fontSize(Typography.CAPTION + this.fontOffset)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.accentColor())
      }
    }
    .width('100%')
    .padding({ left: 14, right: 13, top: 13, bottom: 13 })
    .borderRadius($r('app.float.radius_md'))
    .backgroundColor(this.backgroundColorOf())
    .border({
      width: this.state === OptionState.NORMAL ? 1 : 1.5,
      color: this.state === OptionState.NORMAL ? $r('app.color.line_divider') : this.accentColor()
    })
    .onClick(() => {
      this.onTap()
    })
  }
}
