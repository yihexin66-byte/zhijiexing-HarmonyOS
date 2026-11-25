import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window, PersistenceV2, AppStorageV2 } from '@kit.ArkUI';
import { FontSetting, BackgroundMonitor, StateKeys, Logger, PreferencesUtil, SessionManager, setTokenProvider, BreakpointSystem, FormSessionStore } from '@zhititong/common';
import { pushSessionState } from '../recommendformability/RecommendCardSync';
import { receiveCardEntry } from './CardEntry';

const DOMAIN = 0x0000;

// 工程日志口径：文件顶层 const（切后台计数链路排查用）
const logger: Logger = new Logger('EntryAbility');

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    // ① 注入上下文：PreferencesUtil 从此可读写磁盘（必须最先）
    PreferencesUtil.init(this.context);
    // ② 把上次会话从磁盘恢复到内存与运行态
    SessionManager.loadFromDisk();
    // ②-1 绑定与卡片共享的会话存储，并同步一次当前登录态
    SessionManager.bindFormSession(new FormSessionStore(this.context));
    // ②-2 登录、退出后主动通知桌面卡片
    SessionManager.setSessionListener((loggedIn: boolean) => pushSessionState(this.context, loggedIn));
    // ③ 激活 6-1 埋好的 TokenProvider 注入点——整条 Token 自动注入链路通电
    setTokenProvider(() => SessionManager.getToken());
    // ④ 冷启动：如果是点击卡片拉起，登记待处理的试卷
    receiveCardEntry(want, 'onCreate');
  }

  // 热启动：应用已在后台运行时，点击卡片会进入这里
  onNewWant(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    receiveCardEntry(want, 'onNewWant');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 一多：先注册断点，首帧就能拿到正确的 sm / md / lg
    BreakpointSystem.register(windowStage);

    windowStage.loadContent('pages/AppNavigation', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      // V2 应用级状态：建立全局字号"内存单例 + 自动持久化"
      PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting());
    });

    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
    // 一多：注销窗口尺寸监听
    BreakpointSystem.unregister();
  }

  onForeground(): void {
    // Ability has brought to foreground
    // 预留：回到前台暂无逻辑，保留回调以完整呈现生命周期对
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
    // 应用切到后台：考试进行中则记一次（防作弊计数）
    // 是否计数由监视器按 monitoring 状态自行判断，Ability 不掺和业务规则
    const monitor = AppStorageV2.connect(BackgroundMonitor, StateKeys.BACKGROUND_MONITOR,
      () => new BackgroundMonitor())!;
    monitor.increase();
    logger.info(`切后台上报完成：monitoring=${monitor.monitoring}, count=${monitor.count}`);
  }
}