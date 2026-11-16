import { Typography } from '../theme/Typography'

/**
 * 通用输入框（实训 8-3 协作卡 A）
 * 读稿：高 48、左右 padding 16、图标文字间距 10、圆角 12、bg_card 底；
 * 描边默认 line/divider 1，聚焦 brand/primary 1.5，错误 status/error 1.5；
 * 错误提示为下方 说明 12/16 status/error 文字（外层 gap 6）；禁用整行 40% 透明度；
 * 有内容且未禁用时右侧 ic_xcircle 清除。
 * 注意：禁用参数命名 disabled，不能用 enabled（与通用属性冲突会编译报错）。
 */
@ComponentV2
export struct ZtInput {
  @Param text: string = ''
  @Param placeholder: string = ''
  @Param icon: ResourceStr = ''
  @Param password: boolean = false
  @Param errorText: string = ''
  @Param disabled: boolean = false
  @Event onChange: (value: string) => void = (value: string) => {}
  @Local focused: boolean = false

  private strokeColor(): ResourceColor {
    if (this.errorText.length > 0) {
      return $r('app.color.status_error')
    }
    if (this.focused) {
      return $r('app.color.brand_primary')
    }
    return $r('app.color.line_divider')
  }

  private strokeWidth(): number {
    return (this.focused || this.errorText.length > 0) ? 1.5 : 1
  }

  build() {
    Column({ space: 6 }) {
      Row({ space: 10 }) {
        if (this.icon !== '') {
          Image(this.icon)
            .width(18)
            .height(18)
            .fillColor($r('app.color.text_tertiary'))
        }
        TextInput({ text: this.text, placeholder: this.placeholder })
          .layoutWeight(1)
          .height(30)
          .fontSize(Typography.scaled(Typography.BODY, 0))
          .fontColor($r('app.color.text_primary'))
          .placeholderColor($r('app.color.text_tertiary'))
          .placeholderFont({ size: Typography.BODY })
          .backgroundColor(Color.Transparent)
          .borderWidth(0)
          .padding(0)
          .type(this.password ? InputType.Password : InputType.Normal)
          .showPasswordIcon(false)
          .enabled(!this.disabled)
          .onFocus(() => {
            this.focused = true
          })
          .onBlur(() => {
            this.focused = false
          })
          .onChange((value: string) => {
            this.onChange(value)
          })
        if (this.text.length > 0 && !this.disabled) {
          Image($r('app.media.ic_xcircle'))
            .width(18)
            .height(18)
            .fillColor($r('app.color.text_tertiary'))
            .onClick(() => {
              this.onChange('')
            })
        }
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor($r('app.color.bg_card'))
      .borderRadius($r('app.float.radius_md'))
      .border({ width: this.strokeWidth(), color: this.strokeColor() })
      .opacity(this.disabled ? 0.4 : 1)

      if (this.errorText.length > 0) {
        Text(this.errorText)
          .fontSize(Typography.CAPTION)
          .lineHeight(16)
          .fontColor($r('app.color.status_error'))
          .width('100%')
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
