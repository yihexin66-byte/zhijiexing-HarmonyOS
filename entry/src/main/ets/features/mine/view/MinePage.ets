/**
 * MinePage — 「我的」页面（实训 8-4 协作卡 A · 按设计稿 P10 手机 sm 还原）
 *
 * 【只换外观、不动逻辑】
 *   viewModel.loadUserInfo / sessionUser / mineStack push 两条记录与证书路由 /
 *   退出登录 SessionManager.logout + pageStack.clear / FONT_LEVELS 档位写回，全部原样保留。
 *   元素一律使用 common 组件：SettingRow、ZtButton（危险样式）；
 *   字号行由 Select 改为 SettingRow 下拉值态 + bindMenu 五档菜单。
 *   设计稿无「我的收藏 / 错题本」两行（原为无跳转死占位），按稿移除渲染。
 *   AI 备考助教：工程主线无 AssistantEntry 组件（项目7 功能未在本线），按稿渲染为纯展示占位。
 *   实训 8-5 卡C：照刷题分栏精讲——md / lg Navigation Split（navBarWidth pick(300,300,340)），
 *   右栏默认显示考试记录；分栏时 replacePathByName 原地替换、sm 仍 pushPathByName（可返回）；
 *   左栏当前右栏显示的 SettingRow 传 selected（SettingRow 唯一新增参数）；页边距 pick(16,24,32)。
 *   sm 外观与 8-4 完全一致；断点只读，不自行监听窗口尺寸。
 */
import { FontSetting, FONT_LEVELS, FontLevel, StateKeys, SessionManager, SessionUser, RouteConstants,
  Typography, SettingRow, ZtButton, ButtonKind,
  BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { MineViewModel } from '../viewModel/MineViewModel'
import { AttemptRecordPage } from './AttemptRecordPage'
import { CertificatePage } from './CertificatePage'

@ComponentV2
export struct MinePage {
  // 三级导航：Mine 域自持子栈（预留）
  @Provider('mineStack') mineStack: NavPathStack = new NavPathStack()
  // 登出要操作根栈
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 页面动态状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: MineViewModel = new MineViewModel()

  // 全局字号设置：connect 同一 key，拿到的是应用级单例（@Trace 变化即刷新本页）
  @Local font: FontSetting = PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting())!

  // 当前登录用户（AppStorageV2 运行态；与 SessionManager 是同一个实例）
  @Local sessionUser: SessionUser = SessionManager.getUser()

  // 字号五档菜单的受控显隐（SettingRow 下拉值态点击打开）
  @Local showFontMenu: boolean = false

  // 断点（只读）：sm 栈式，md / lg 分栏
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // 分栏时右栏正在显示的页签（'record' / 'cert'），用于左栏 SettingRow 高亮
  @Local selectedKey: string = ''

  private isSplit(): boolean {
    return this.bp.current !== Breakpoints.SM
  }

  // 断点变化时：分栏右栏不能空着，默认显示考试记录；已有页面则同步左栏高亮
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

  // 左栏高亮跟随子栈栈顶（sm 切到分栏时停在记录/证书页也能对上高亮）
  private syncSelected(): void {
    const names: string[] = this.mineStack.getAllPathName()
    const top: string = names.length > 0 ? names[names.length - 1] : ''
    if (top === RouteConstants.CERTIFICATE) {
      this.selectedKey = 'cert'
    } else if (top === RouteConstants.ATTEMPT_RECORD) {
      this.selectedKey = 'record'
    }
  }

  // 打开记录 / 证书：分栏时右栏原地替换（不叠页），栈式时压栈（可返回）
  private openMine(route: string, key: string): void {
    this.selectedKey = key
    if (this.isSplit()) {
      this.mineStack.replacePathByName(route, null)
    } else {
      this.mineStack.pushPathByName(route, null)
    }
  }

  /**
   * 当前档位文案（SettingRow 下拉值态显示）
   */
  private getFontLevelLabel(): string {
    const index: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === this.font.fontSize)
    if (index >= 0) {
      return FONT_LEVELS[index].label
    }
    // 找不到匹配：回退到 size 为 0 的"标准"档
    const standard: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === 0)
    return FONT_LEVELS[standard >= 0 ? standard : 0].label
  }

  // 五档菜单：菜单项来自 FONT_LEVELS，选中写回全局字号偏移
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

  // Mine 域内路由注册：记录与证书都是"我的"域内页面，push 后保留底部 Tab
  @Builder
  MineRouter(name: string, param: Object) {
    if (name === RouteConstants.ATTEMPT_RECORD) {
      AttemptRecordPage()
    } else if (name === RouteConstants.CERTIFICATE) {
      CertificatePage()
    }
  }

  // 进入页面时触发用户信息加载（View 只负责触发，业务在 ViewModel 内完成）
  aboutToAppear(): void {
    this.viewModel.loadUserInfo()
  }

  build() {
    Navigation(this.mineStack) {
      Column({ space: 16 }) {
        // ===== 用户信息头：头像 + 用户名 + 签名（无卡片底，直接压在页面背景上） =====
        Row({ space: 16 }) {
          Image($r('app.media.avatar_default'))
            .width(56)
            .height(56)
            .borderRadius(28)
            .objectFit(ImageFit.Cover)
          Column({ space: 4 }) {
            Text(this.sessionUser.username)
              .fontSize(Typography.scaled(Typography.TITLE_1, this.font.fontSize))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(this.viewModel.user.signature)
              .fontSize(Typography.scaled(Typography.BODY, this.font.fontSize))
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding({ top: 8 })

        // ===== 分组一：考试记录 / 我的证书（跳转态 SettingRow；分栏时选中行高亮） =====
        Column() {
          SettingRow({
            icon: $r('app.media.ic_history'),
            title: '考试记录',
            fontOffset: this.font.fontSize,
            selected: this.isSplit() && this.selectedKey === 'record',
            onTap: () => {
              this.openMine(RouteConstants.ATTEMPT_RECORD, 'record')
            }
          })
          Divider().strokeWidth(0.5).color($r('app.color.line_divider')).margin({ left: 48 })
          SettingRow({
            icon: $r('app.media.ic_award'),
            title: '我的证书',
            fontOffset: this.font.fontSize,
            selected: this.isSplit() && this.selectedKey === 'cert',
            onTap: () => {
              this.openMine(RouteConstants.CERTIFICATE, 'cert')
            }
          })
        }
        .width('100%')
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius($r('app.float.radius_card'))
        .clip(true)

        // ===== 分组二：AI 备考助教（工程无 AssistantEntry，按稿纯展示占位） =====
        Row({ space: 12 }) {
          Column({ space: 4 }) {
            Text('AI 备考助教')
              .fontSize(Typography.scaled(Typography.BODY_STEM, this.font.fontSize))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text('考点答疑、查询试卷与证书')
              .fontSize(Typography.scaled(Typography.CAPTION, this.font.fontSize))
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('AI 助教 · 系统组件')
            .fontSize(Typography.BODY_SMALL)
            .fontColor($r('app.color.brand_primary'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .borderRadius($r('app.float.radius_pill'))
            .border({ width: 1, color: $r('app.color.brand_primary'), style: BorderStyle.Dashed })
        }
        .width('100%')
        .padding(16)
        .alignItems(VerticalAlign.Center)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius($r('app.float.radius_card'))

        // ===== 分组三：字号大小（下拉值态 + 五档菜单）/ 关于智题通（跳转态占位） =====
        Column() {
          Row() {
            SettingRow({
              icon: $r('app.media.ic_fontsize'),
              title: '字号大小',
              value: this.getFontLevelLabel(),
              fontOffset: this.font.fontSize,
              onTap: () => {
                this.showFontMenu = true
              }
            })
          }
          .bindMenu(this.showFontMenu, this.fontMenu, {
            placement: Placement.Bottom,
            onDisappear: () => {
              this.showFontMenu = false
            }
          })
          Divider().strokeWidth(0.5).color($r('app.color.line_divider')).margin({ left: 48 })
          SettingRow({
            icon: $r('app.media.ic_info'),
            title: '关于智题通',
            fontOffset: this.font.fontSize
          })
        }
        .width('100%')
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius($r('app.float.radius_card'))
        .clip(true)

        // ===== 退出登录：ZtButton 危险样式通栏，点击逻辑不变 =====
        ZtButton({ text: '退出登录', kind: ButtonKind.DANGER, fullWidth: true, onTap: () => {
          // 先清登录态（内存+运行态立即生效，磁盘异步清理），再清根栈回登录页
          SessionManager.logout()
          // 导航留在 View 层：清空根栈，栈空后显示 Navigation 的内容页，即登录页——登出闭环
          this.pageStack.clear()
        } })
          .margin({ top: 8 })

        Blank()
      }
      .width('100%')
      .height('100%')
      .padding({ left: this.bp.pick(16, 24, 32), right: this.bp.pick(16, 24, 32), bottom: 16 })
      .alignItems(HorizontalAlign.Start)
      .backgroundColor($r('app.color.bg_page'))
    }
    .navDestination(this.MineRouter)
    .hideTitleBar(true)
    // 一多写法②：导航模式随断点——sm 栈式，md / lg 分栏（左「我的」、右记录/证书）
    .mode(this.isSplit() ? NavigationMode.Split : NavigationMode.Stack)
    .navBarWidth(this.bp.pick(300, 300, 340))
  }
}
