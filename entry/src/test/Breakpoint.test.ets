import { describe, it, expect } from '@ohos/hypium'
import { Breakpoints, BreakpointState } from '@zhititong/common'

export default function breakpointTest() {
  describe('breakpointFromWidthTest', () => {
    // 常规：手机宽度落 sm
    it('should_map_phone_width_to_sm', 0, () => {
      expect(Breakpoints.fromWidth(400)).assertEqual(Breakpoints.SM)
    })
    // 边界：600、840 两条分界线，左闭右开
    it('should_switch_at_600_and_840', 0, () => {
      expect(Breakpoints.fromWidth(599.9)).assertEqual(Breakpoints.SM)
      expect(Breakpoints.fromWidth(600)).assertEqual(Breakpoints.MD)
      expect(Breakpoints.fromWidth(839.9)).assertEqual(Breakpoints.MD)
      expect(Breakpoints.fromWidth(840)).assertEqual(Breakpoints.LG)
    })
    // 边界：极窄窗口（< 320vp）也按 sm 处理
    it('should_treat_very_narrow_window_as_sm', 0, () => {
      expect(Breakpoints.fromWidth(280)).assertEqual(Breakpoints.SM)
    })
  })
  describe('breakpointStateTest', () => {
    // 只有跨档才算"切换"，同档内宽度变化只更新 widthVp
    it('should_report_change_only_when_crossing', 0, () => {
      const state = new BreakpointState()
      expect(state.update(400)).assertEqual(false)
      expect(state.update(700)).assertEqual(true)
      expect(state.current).assertEqual(Breakpoints.MD)
      expect(state.update(720)).assertEqual(false)
      expect(state.widthVp).assertEqual(720)
    })
    // pick：按当前断点三选一
    it('should_pick_value_by_breakpoint', 0, () => {
      const state = new BreakpointState()
      expect(state.pick<number>(1, 2, 3)).assertEqual(1)
      state.update(700)
      expect(state.pick<number>(1, 2, 3)).assertEqual(2)
      state.update(1000)
      expect(state.pick<number>(1, 2, 3)).assertEqual(3)
    })
  })
}
