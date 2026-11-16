/**
 * 断点：把窗口宽度（vp）翻译成 sm / md / lg 三档，分界值与设计稿 breakpoint 变量一致。
 *   sm：手机（< 600vp，含 < 320vp 的极窄窗口）
 *   md：折叠屏展开、平板分屏（600 ~ 840vp）
 *   lg：平板（≥ 840vp）
 */
export class Breakpoints {
  static readonly SM: string = 'sm'
  static readonly MD: string = 'md'
  static readonly LG: string = 'lg'
  static readonly MD_MIN_WIDTH: number = 600
  static readonly LG_MIN_WIDTH: number = 840

  /** 宽度 → 断点：纯函数，便于单测 */
  static fromWidth(widthVp: number): string {
    if (widthVp >= Breakpoints.LG_MIN_WIDTH) {
      return Breakpoints.LG
    }
    if (widthVp >= Breakpoints.MD_MIN_WIDTH) {
      return Breakpoints.MD
    }
    return Breakpoints.SM
  }
}

/**
 * 断点状态：应用级单例，存放在 AppStorageV2（由 BreakpointSystem 写入，页面只读）。
 * current 带 @Trace，页面在 build 里读它，断点一变页面自动刷新。
 */
@ObservedV2
export class BreakpointState {
  @Trace current: string = Breakpoints.SM
  @Trace widthVp: number = 0

  /** 写入新宽度；跨断点时返回 true */
  update(widthVp: number): boolean {
    this.widthVp = widthVp
    const next: string = Breakpoints.fromWidth(widthVp)
    if (next === this.current) {
      return false
    }
    this.current = next
    return true
  }

  /** 按当前断点三选一：页面写 bp.pick(1, 2, 3) 代替 if/else */
  pick<T>(sm: T, md: T, lg: T): T {
    if (this.current === Breakpoints.LG) {
      return lg
    }
    if (this.current === Breakpoints.MD) {
      return md
    }
    return sm
  }
}
