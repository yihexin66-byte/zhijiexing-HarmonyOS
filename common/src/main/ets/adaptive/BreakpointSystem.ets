import { AppStorageV2, display, window } from '@kit.ArkUI'
import { Logger } from '../log/Logger'
import { StateKeys } from '../constants/StateKeys'
import { BreakpointState } from './Breakpoint'

/**
 * 断点系统：在 UIAbility 里监听主窗口尺寸，换算成 vp 后写入应用级 BreakpointState。
 * 窗口变化（折叠屏开合、平板转屏、分屏拖动）都会触发 windowSizeChange。
 */
export class BreakpointSystem {
  private static logger: Logger = new Logger('Breakpoint')
  private static mainWindow: window.Window | null = null
  private static onSizeChange: Callback<window.Size> = (size: window.Size): void => {
    BreakpointSystem.applyWidth(size.width)
  }

  /** 页面与 ViewModel 读断点的统一入口 */
  static getState(): BreakpointState {
    return AppStorageV2.connect(BreakpointState, StateKeys.BREAKPOINT, () => new BreakpointState())!
  }

  /** EntryAbility.onWindowStageCreate 中、loadContent 之前调用 */
  static register(windowStage: window.WindowStage): void {
    try {
      const win: window.Window = windowStage.getMainWindowSync()
      BreakpointSystem.mainWindow = win
      BreakpointSystem.applyWidth(win.getWindowProperties().windowRect.width, false)
      BreakpointSystem.logger.info(`初始断点 ${BreakpointSystem.getState().current}` +
        `（窗口宽 ${Math.round(BreakpointSystem.getState().widthVp)}vp）`)
      win.on('windowSizeChange', BreakpointSystem.onSizeChange)
    } catch (err) {
      BreakpointSystem.logger.error(`断点注册失败：${JSON.stringify(err)}`)
    }
  }

  /** EntryAbility.onWindowStageDestroy 中调用 */
  static unregister(): void {
    if (BreakpointSystem.mainWindow !== null) {
      BreakpointSystem.mainWindow.off('windowSizeChange', BreakpointSystem.onSizeChange)
      BreakpointSystem.mainWindow = null
    }
  }

  /** px → vp，再交给 BreakpointState 判断是否跨档（启动时由 register 统一打印，不重复记切换） */
  private static applyWidth(widthPx: number, logChange: boolean = true): void {
    const widthVp: number = widthPx / display.getDefaultDisplaySync().densityPixels
    const state: BreakpointState = BreakpointSystem.getState()
    if (state.update(widthVp) && logChange) {
      BreakpointSystem.logger.info(`断点切换 → ${state.current}（窗口宽 ${Math.round(widthVp)}vp）`)
    }
  }
}
