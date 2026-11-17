import { describe, it, expect } from '@ohos/hypium'
// 别名导出见 common/Index.ets：组件版支持 h:mm:ss，与 TimeUtils 版同名故走别名
import { formatCountdownBadge as formatCountdown } from '@zhititong/common'

export default function countdownTest(): void {
  describe('formatCountdownTest', () => {
    // 边界1：0 秒
    it('should_format_zero_as_00_00', 0, () => {
      expect(formatCountdown(0)).assertEqual('00:00')
    })
    // 边界2：59 秒仍为分秒
    it('should_format_59_as_00_59', 0, () => {
      expect(formatCountdown(59)).assertEqual('00:59')
    })
    // 边界3：60 秒进位为 1 分
    it('should_format_60_as_01_00', 0, () => {
      expect(formatCountdown(60)).assertEqual('01:00')
    })
    // 边界4：3599 秒仍是分秒（59:59）
    it('should_format_3599_as_59_59', 0, () => {
      expect(formatCountdown(3599)).assertEqual('59:59')
    })
    // 边界5：3600 秒起切 h:mm:ss
    it('should_format_3600_as_1_00_00', 0, () => {
      expect(formatCountdown(3600)).assertEqual('1:00:00')
    })
    // 附加：负数按 0 处理
    it('should_clamp_negative_to_zero', 0, () => {
      expect(formatCountdown(-10)).assertEqual('00:00')
    })
  })
}
