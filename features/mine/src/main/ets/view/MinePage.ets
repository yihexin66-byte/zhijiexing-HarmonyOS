/**
 * MinePage — 参考“智解星”我的页重做（第一阶段）
 *
 * 保留：考试记录 / 证书路由、分栏高亮、字号五档、退出登录与清根栈。
 * 新增：蓝色个人资料卡、今日目标、三列统计、分组工具入口。
 * 资料编辑、错题本、收藏与独立学习设置页属于后续阶段。
 */
import { FontSetting, FONT_LEVELS, FontLevel, StateKeys, SessionManager, SessionUser, RouteConstants,
  StudyPreferences, BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { MineViewModel } from '../viewModel/MineViewModel'

@ComponentV2
export struct MinePage {
  @Provider('mineStack') mineStack: NavPathStack = new NavPathStack()
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()
  @Local viewModel: MineViewModel = new MineViewModel()
  @Local font: FontSetting = PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting())!
  @Local pref: StudyPreferences = PersistenceV2.connect(StudyPreferences, StateKeys.STUDY_PREFERENCES, () => new StudyPreferences())!
  @Local sessionUser: SessionUser = SessionManager.getUser()
  @Local showFontMenu: boolean = false
  @Local bp: BreakpointState = BreakpointSystem.getState()
  @Local selectedKey: string = ''

  @Event onGoGrowth: () => void = () => {}

  private isSplit(): boolean {
    return this.bp.current !== Breakpoints.SM
  }

  aboutToAppear(): void {
    this.viewModel.loadUserInfo()
    this.viewModel.loadOverview()
  }

  @Monitor('bp.current')
  onLayoutChanged(): void {
    this.ensureDetail()
  }

  private ensureDetail(): void {
    if (!this.isSplit()) {
      return
    }
    if (this.mineStack.size() === 0) {
      this.selectedKey = 'record'
      this.mineStack.pushPathByName(RouteConstants.ATTEMPT_RECORD, null)
      return
    }
    this.syncSelected()
  }

  private syncSelected(): void {
    const names: string[] = this.mineStack.getAllPathName()
    const top: string = names.length > 0 ? names[names.length - 1] : ''
    if (top === RouteConstants.CERTIFICATE) {
      this.selectedKey = 'cert'
    } else if (top === RouteConstants.ATTEMPT_RECORD) {
      this.selectedKey = 'record'
    }
  }

  private openMine(route: string, key: string): void {
    this.selectedKey = key
    if (this.isSplit()) {
      this.mineStack.replacePathByName(route, null)
    } else {
      this.mineStack.pushPathByName(route, null)
    }
  }

  private fontLevelLabel(): string {
    const index: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === this.font.fontSize)
    if (index >= 0) {
      return FONT_LEVELS[index].label
    }
    const standard: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === 0)
    return FONT_LEVELS[standard >= 0 ? standard : 0].label
  }

  private showPhaseTip(name: string): void {
    this.getUIContext().getPromptAction().showToast({ message: `${name}将在下一阶段接入` })
  }

  private displayName(): string {
    return this.sessionUser.displayName !== '' ? this.sessionUser.displayName : this.sessionUser.username
  }

  private avatarSource(): ResourceStr {
    return this.sessionUser.avatarPath !== '' ? this.sessionUser.avatarPath : $r('app.media.avatar_mascot')
  }

  private goalProgress(): number {
    if (this.pref.dailyGoal <= 0) {
      return 0
    }
    return Math.min(1, this.viewModel.todayMinutes / this.pref.dailyGoal)
  }

  private openSettings(): void {
    this.pageStack.pushPathByName(RouteConstants.SETTINGS, null)
  }

  private confirmLogout(): void {
    AlertDialog.show({
      title: '退出登录',
      message: '退出后仍保留本地学习数据。',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '退出',
        fontColor: $r('app.color.status_error'),
        action: () => {
          SessionManager.logout()
          this.pageStack.clear()
        }
      }
    })
  }

  @Builder
  fontMenu() {
    Menu() {
      ForEach(FONT_LEVELS, (level: FontLevel) => {
        MenuItem({ content: level.label })
          .onClick(() => {
            this.font.fontSize = level.size
            this.showFontMenu = false
          })
      }, (level: FontLevel) => level.label)
    }
  }

  @Builder
  topBar() {
    Row() {
      Text('我的')
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Blank()
      Column() {
        Image($r('app.media.ic_settings'))
          .width(19)
          .height(19)
          .fillColor($r('app.color.text_secondary'))
      }
      .width(36)
      .height(36)
      .justifyContent(FlexAlign.Center)
      .borderRadius(18)
      .backgroundColor($r('app.color.bg_card'))
      .onClick(() => {
        this.openSettings()
      })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ top: 8 })
  }

  @Builder
  profileCard() {
    Column() {
      Row({ space: 14 }) {
        Image(this.avatarSource())
          .width(54)
          .height(54)
          .borderRadius(27)
          .objectFit(ImageFit.Cover)
          .border({ width: 2, color: '#66FFFFFF' })
          .onClick(() => {
            this.openSettings()
          })
        Column({ space: 4 }) {
          Text(this.displayName())
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .onClick(() => {
              this.openSettings()
            })
          Row({ space: 5 }) {
            Text(this.sessionUser.role === 'ADMIN' ? '管理员' : '学员')
              .fontSize(9)
              .fontColor(Color.White)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .borderRadius(6)
              .backgroundColor('#33FFFFFF')
            Text('鸿蒙认证 · 应用开发')
              .fontSize(10)
              .fontColor('#DCE7FF')
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Image($r('app.media.ic_award'))
          .width(26)
          .height(26)
          .fillColor('#FFD98A')
          .onClick(() => {
            this.openMine(RouteConstants.CERTIFICATE, 'cert')
          })
      }
      .width('100%')

      Row({ space: 12 }) {
        Column({ space: 2 }) {
          Text('今日目标')
            .fontSize(10)
            .fontColor('#DCE7FF')
          Text(`${this.viewModel.todayMinutes} / ${this.pref.dailyGoal} 分钟`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text('编辑资料')
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor('#3F6FE8')
          .padding({ left: 12, right: 12, top: 7, bottom: 7 })
          .borderRadius(10)
          .backgroundColor(Color.White)
          .onClick(() => {
            this.openSettings()
          })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 11, bottom: 11 })
      .borderRadius(14)
      .backgroundColor('#22FFFFFF')
      .margin({ top: 16 })

      Row() {
        Row()
          .width(`${this.goalProgress() * 100}%`)
          .height(4)
          .borderRadius(2)
          .backgroundColor(Color.White)
      }
      .width('100%')
      .height(4)
      .borderRadius(2)
      .backgroundColor('#33FFFFFF')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(20)
    .borderRadius(24)
    .linearGradient({
      angle: 90,
      colors: [['#6B97FF', 0], ['#5B8CFF', 0.55], ['#3F6FE8', 1]]
    })
  }

  @Builder
  statCell(value: string, label: string, action: () => void) {
    Column({ space: 2 }) {
      Text(value)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
    .padding({ top: 13, bottom: 13 })
    .borderRadius(16)
    .backgroundColor($r('app.color.bg_card'))
    .onClick(action)
  }

  @Builder
  statsRow() {
    Row({ space: 10 }) {
      this.statCell(this.viewModel.totalHoursText(), '学习时长', () => {
        this.onGoGrowth()
      })
      this.statCell(`${this.viewModel.attemptCount}`, '刷题次数', () => {
        this.openMine(RouteConstants.ATTEMPT_RECORD, 'record')
      })
      this.statCell(`${this.viewModel.certificateCount}`, '我的证书', () => {
        this.openMine(RouteConstants.CERTIFICATE, 'cert')
      })
    }
    .width('100%')
  }

  @Builder
  groupTitle(title: string) {
    Text(title)
      .fontSize(12)
      .fontColor($r('app.color.text_tertiary'))
      .padding({ left: 4, bottom: 8 })
  }

  @Builder
  menuRow(icon: Resource, iconColor: ResourceColor, iconBg: ResourceColor, title: string,
    subtitle: string, tail: string, action: () => void, danger: boolean = false) {
    Row({ space: 12 }) {
      Column() {
        Image(icon)
          .width(19)
          .height(19)
          .fillColor(iconColor)
      }
      .width(38)
      .height(38)
      .justifyContent(FlexAlign.Center)
      .borderRadius(12)
      .backgroundColor(iconBg)

      Column({ space: 2 }) {
        Text(title)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(danger ? $r('app.color.status_error') : $r('app.color.text_primary'))
        if (subtitle.length > 0) {
          Text(subtitle)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
            .maxLines(1)
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      if (tail.length > 0) {
        Text(tail)
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
      }
      if (!danger) {
        Image($r('app.media.ic_right'))
          .width(13)
          .height(13)
          .fillColor($r('app.color.text_tertiary'))
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 13, bottom: 13 })
    .alignItems(VerticalAlign.Center)
    .onClick(action)
  }

  @Builder
  dividerRow() {
    Divider()
      .strokeWidth(1)
      .color('#B3E9EEF5')
      .margin({ left: 66, right: 16 })
  }

  @Builder
  toolsCard() {
    Column() {
      this.menuRow($r('app.media.ic_history'), '#3F6FE8', '#EAF1FF', '刷题记录',
        this.viewModel.attemptCount > 0 ? `已完成 ${this.viewModel.attemptCount} 套试卷` : '还没有考试记录',
        '', () => {
          this.openMine(RouteConstants.ATTEMPT_RECORD, 'record')
        })
      this.dividerRow()
      this.menuRow($r('app.media.ic_award'), '#FFB347', '#FFF2DF', '学习证书',
        this.viewModel.certificateCount > 0 ? `已获得 ${this.viewModel.certificateCount} 张证书` : '通过考试即可获得',
        '', () => {
          this.openMine(RouteConstants.CERTIFICATE, 'cert')
        })
      this.dividerRow()
      this.menuRow($r('app.media.ic_flag'), '#F06767', '#FFECEC', '错题本', '复盘时自动收集错题',
        '', () => {
          this.pageStack.pushPathByName(RouteConstants.WRONG_BOOK, null)
        })
      this.dividerRow()
      this.menuRow($r('app.media.ic_bookmark'), '#A78BFA', '#F1ECFF', '我的收藏', '收藏重点题目随时回看',
        '', () => {
          this.pageStack.pushPathByName(RouteConstants.BOOKMARKS, null)
        })
    }
    .width('100%')
    .borderRadius(20)
    .backgroundColor($r('app.color.bg_card'))
    .clip(true)
    .border({ width: 1, color: '#66E9EEF5' })
  }

  @Builder
  settingsCard() {
    Column() {
      Row() {
        this.menuRow($r('app.media.ic_fontsize'), '#3F6FE8', '#EAF1FF', '字号大小',
          `当前：${this.fontLevelLabel()}`, this.fontLevelLabel(), () => {
            this.showFontMenu = true
          })
      }
      .bindMenu(this.showFontMenu, this.fontMenu, {
        placement: Placement.Bottom,
        onDisappear: () => {
          this.showFontMenu = false
        }
      })
      this.dividerRow()
      this.menuRow($r('app.media.ic_info'), '#6B7A90', '#F1F3F5', '关于智解星', '版本 v1.0.0',
        '', () => {
          this.showPhaseTip('关于页')
        })
      this.dividerRow()
      this.menuRow($r('app.media.ic_logout'), '#F06767', '#FFECEC', '退出登录', '退出后仍保留本地学习数据',
        '', () => {
          this.confirmLogout()
        }, true)
    }
    .width('100%')
    .borderRadius(20)
    .backgroundColor($r('app.color.bg_card'))
    .clip(true)
    .border({ width: 1, color: '#66E9EEF5' })
  }

  build() {
    Navigation(this.mineStack) {
      Scroll() {
        Column({ space: 16 }) {
          this.topBar()
          this.profileCard()
          this.statsRow()
          Column() {
            this.groupTitle('学习工具')
            this.toolsCard()
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          Column() {
            this.groupTitle('账号与设置')
            this.settingsCard()
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Column({ space: 2 }) {
            Text('智解星 v1.0.0')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
            Text('刷题 · 解析 · 成长')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .margin({ top: 2 })

          Blank().height(10)
        }
        .width('100%')
        .padding({ left: this.bp.pick(20, 24, 32), right: this.bp.pick(20, 24, 32), top: 6, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .linearGradient({
        angle: 180,
        colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
      })
    }
    .hideTitleBar(true)
    .mode(this.isSplit() ? NavigationMode.Split : NavigationMode.Stack)
    .navBarWidth(this.bp.pick(300, 300, 340))
  }
}
