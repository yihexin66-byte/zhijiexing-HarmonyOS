import { describe, it, expect } from '@ohos/hypium'
import { reviewOptionState, OptionState } from '@zhititong/common'

// reviewOptionState 纯函数：由「正确项 / 我的作答」两个布尔推导五态之一
export default function optionCardTest(): void {
  describe('reviewOptionStateTest', () => {
    // 断言1：又对又选 → 对选
    it('should_return_right_when_both_true', 0, () => {
      expect(reviewOptionState(true, true)).assertEqual(OptionState.RIGHT)
    })
    // 断言2：是正确项但没选 → 正确答案
    it('should_return_correct_when_only_correct', 0, () => {
      expect(reviewOptionState(true, false)).assertEqual(OptionState.CORRECT)
    })
    // 断言3：选了但不是正确项 → 错选
    it('should_return_wrong_when_only_mine', 0, () => {
      expect(reviewOptionState(false, true)).assertEqual(OptionState.WRONG)
    })
    // 断言4：两者皆假 → 未选
    it('should_return_normal_when_both_false', 0, () => {
      expect(reviewOptionState(false, false)).assertEqual(OptionState.NORMAL)
    })
    // 断言5：返回值始终落在枚举五值之内
    it('should_stay_within_five_states', 0, () => {
      const cases: OptionState[] = [
        reviewOptionState(true, true),
        reviewOptionState(true, false),
        reviewOptionState(false, true),
        reviewOptionState(false, false)
      ]
      cases.forEach((s: OptionState) => {
        expect(s >= OptionState.NORMAL && s <= OptionState.RIGHT).assertTrue()
      })
    })
  })
}
