import { Typography } from '../theme/Typography'

/**
 * 倒计时格式化：mm:ss；超过 1 小时为 h:mm:ss；负数按 0 处理。
 * 例：0→"00:00"，59→"00:59"，60→"01:00"，3599→"59:59"，3600→"1:00:00"
 */
export function formatCountdown(seconds: number): string {
  const total = Math.max(0, Math.floor(seconds))
  const h = Math.floor(total / 3600)
  const m = Math.floor((total % 3600) / 60)
  const s = total % 60
  const mm = m < 10 ? `0${m}` : `${m}`
  const ss = s < 10 ? `0${s}` : `${s}`
  if (h > 0) {
    return `${h}:${mm}:${ss}`
  }
  return `${mm}:${ss}`
}

/**
 * 倒计时徽标（实训 8-3 协作卡 B）
 * 变体轴「状态: 正常/紧急」：剩余秒数 <= urgentSeconds（默认 300）即紧急态。
 * 该集在画布视口外未精读，配色按令牌惯例（正常 brand-soft/brand，紧急 error-soft/error），
 * 已记入「拿不准」。
 */
@ComponentV2
export struct CountdownBadge {
  @Param seconds: number = 0
  @Param urgentSeconds: number = 300

  private urgent(): boolean {
    return this.seconds <= this.urgentSeconds
  }

  build() {
    Row({ space: 4 }) {
      Image($r('app.media.ic_clock'))
        .width(14)
        .height(14)
        .fillColor(this.urgent() ? $r('app.color.status_error') : $r('app.color.brand_primary'))
      Text(formatCountdown(this.seconds))
        .fontSize(Typography.BODY_SMALL)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.urgent() ? $r('app.color.status_error') : $r('app.color.brand_primary'))
        .fontFeature("'tnum' on")
    }
    .padding({ left: 10, right: 10, top: 4, bottom: 4 })
    .backgroundColor(this.urgent() ? $r('app.color.status_error_soft') : $r('app.color.brand_primary_soft'))
    .borderRadius(8)
  }
}
