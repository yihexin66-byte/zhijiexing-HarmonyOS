/**
 * MinePage — 「我的」页面组件（View 层）
 *
 * 【作用】
 *   展示用户信息卡片 + 设置功能列表 + 退出登录按钮。
 *   被 MainPage.ets 通过 import 引入，放在 TabContent 中调用。
 *
 * 【分层职责（View 层）】
 *   零业务判断：用户昵称与签名来自 MineViewModel，四个设置项为纯静态展示；
 *   导航留在本层：退出登录操作根栈 pageStack.clear() 回登录页。
 *
 * 【域根结构（必须原样保留）】
 *   Navigation(mineStack) 自持子栈 + MineRouter 域内路由注册（预留）。
 */
import { CommonConstants } from '@zhititong/common'
import { FontSetting, FONT_LEVELS, FontLevel, StateKeys, SessionManager, SessionUser, RouteConstants } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { MineViewModel } from '../viewModel/MineViewModel'
import { AttemptRecordPage } from './AttemptRecordPage'
import { CertificatePage } from './CertificatePage'

// ===== 设置条目子组件 =====
// 作用：渲染一行设置项，左边是图标块 + 标题，右边是箭头 >
// 注意：没有 export，只能在 MinePage.ets 内部使用；点击回调由父组件注入（导航不在子组件里做）
// 版式（iOS 科技风）：图标走 iOS 设置页口径的"纯色圆角块 + 白符号"，每行按语义给不同色（父层传入，本组件不做判定）；
// 行顶画发丝线（左端缩进到文字起笔处），分组白卡由父层给
@ComponentV2
struct SettingItem {
  // @Param：父组件传入的标题文字
  @Param title: string = ''
  // 行首图标资源标识（如 'sys.symbol.star'）；传空串则该行不渲染图标块
  @Param icon: string = ''
  // 行首图标块底色：由父组件按语义指定，纯展示参数
  @Param iconColor: ResourceColor = CommonConstants.COLOR_PRIMARY
  // @Event：点击回调（父组件决定跳哪里；未传则此行仅作展示）
  @Event onTap: () => void = () => {}

  build() {
    Column() {
      // 行顶发丝线，左端缩进 56（行内边距 16 + 图标块 28 + 间距 12）
      Divider()
        .color(CommonConstants.COLOR_HAIRLINE)
        .strokeWidth(1)
        .margin({ left: 56 })

      // 一行：图标块 + 标题 + 空白 + 箭头 >
      Row() {
        // 图标走系统符号库，不需要额外素材
        if (this.icon !== '') {
          Column() {
            SymbolGlyph($r(this.icon))
              .fontSize(16)
              .fontColor([CommonConstants.COLOR_TEXT_ON_DARK]) // 白符号压在色块上（iOS 设置页口径）
          }
          .width(28)
          .height(28)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.iconColor)                     // 每行一个语义色，不再全站同一个渐变
          .borderRadius(CommonConstants.RADIUS_CHIP)           // 小方块圆角 8
          .margin({ right: CommonConstants.SPACE_XS + 4 })     // 与标题间距 12
        }

        Text(this.title)
          .fontSize(CommonConstants.FONT_BODY)
          .fontWeight(FontWeight.Medium)                       // 行标题中等字重，与右侧灰色元信息拉开对比
          .fontColor(CommonConstants.COLOR_TEXT_MAIN)        // 主文本色

        Blank()   // Blank 自动填充剩余空间，把箭头推到最右边

        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(16)
          .fontColor([CommonConstants.COLOR_TEXT_HINT])      // 箭头灰色
      }
      .width('100%')
      .height(CommonConstants.BTN_HEIGHT)                  // 行高 50
      .padding({ left: CommonConstants.SPACE_M, right: CommonConstants.SPACE_M }) // 左右内边距 16
      .alignItems(VerticalAlign.Center)                    // 垂直居中
      .onClick(() => {
        this.onTap()
      })
    }
    .width('100%')
  }
}

// ===== 「我的」页面主组件（导出给外部使用）=====
// export 是必须的！没有它 MainPage 就 import 不到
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

  // 五档下拉选项：由 FONT_LEVELS 单一数据源派生（value 取档位文案）
  private fontOptions: SelectOption[] = FONT_LEVELS.map((level: FontLevel): SelectOption => {
    const option: SelectOption = { value: level.label }
    return option
  })

  /**
   * 当前字号偏移量对应的档位下标（反查失败回退"标准"档）
   */
  private getLevelIndex(): number {
    const index: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === this.font.fontSize)
    if (index >= 0) {
      return index
    }
    // 找不到匹配：回退到 size 为 0 的"标准"档
    const standard: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === 0)
    return standard >= 0 ? standard : 0
  }

  /**
   * 当前档位文案（Select 收起态显示）
   */
  private getLevelLabel(): string {
    return FONT_LEVELS[this.getLevelIndex()].label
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
      // 整个页面用 Column 纵向排列
      Column() {
        // ===== 用户信息卡片 =====
        // Row 横向：左侧头像 + 右侧用户名/签名
        Row() {
          // 左侧：头像（圆形）
          Image($r('app.media.ic_app'))                    // 引用应用图标
            .width(60)
            .height(60)
            .borderRadius(30)                              // 圆角 30 → 圆形
            .objectFit(ImageFit.Cover)                     // 裁剪铺满

          // 右侧：用户名 + 个性签名（数据来自 ViewModel）
          Column() {
            Text(this.sessionUser.username)
              .fontSize(CommonConstants.FONT_SUBTITLE + this.font.fontSize)  // 基准 18 + 全局偏移
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)
              .fontWeight(FontWeight.Bold)                 // 加粗

            Text(this.viewModel.user.signature)
              .fontSize(CommonConstants.FONT_CAPTION + this.font.fontSize)   // 基准 14 + 全局偏移
              .fontColor(CommonConstants.COLOR_TEXT_SUB)   // 次文本色
              .margin({ top: CommonConstants.SPACE_M })    // 与用户名间距 16
          }
          .alignItems(HorizontalAlign.Start)               // 左对齐
          .margin({ left: CommonConstants.SPACE_M })       // 与头像间距 16
        }
        .width('100%')
        .backgroundColor(CommonConstants.COLOR_BG_CARD)        // 白底卡片（iOS 分组卡）
        .borderRadius(CommonConstants.RADIUS_CARD)             // 圆角 16
        .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
        .padding(CommonConstants.SPACE_M)                      // 内边距 16
        .alignItems(VerticalAlign.Center)                      // 垂直居中

        // ===== 设置功能列表 =====
        Column() {
          // 「字号大小」：五档下拉，选择后写入全局状态（用户名/签名即时缩放）
          // 本行字号固定：设置行自身不参与缩放
          Row() {
            // 图标块与下方 SettingItem 同款：纯色圆角块 + 白符号（本行取靛色）
            Column() {
              SymbolGlyph($r('sys.symbol.textformat'))
                .fontSize(16)
                .fontColor([CommonConstants.COLOR_TEXT_ON_DARK])
            }
            .width(28)
            .height(28)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(CommonConstants.COLOR_ACCENT_INDIGO)
            .borderRadius(CommonConstants.RADIUS_CHIP)
            .margin({ right: CommonConstants.SPACE_XS + 4 })

            Text('字号大小')
              .fontSize(CommonConstants.FONT_BODY)
              .fontWeight(FontWeight.Medium)
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)

            Blank()

            Select(this.fontOptions)
              .selected(this.getLevelIndex())
              .value(this.getLevelLabel())
              .font({ size: CommonConstants.FONT_BODY })
              .onSelect((index: number) => {
                // 档位 → 偏移量：FONT_LEVELS 是唯一数据源
                this.font.fontSize = FONT_LEVELS[index].size
              })
          }
          .width('100%')
          .height(CommonConstants.BTN_HEIGHT)                  // 行高与相邻设置行一致
          .padding({ left: CommonConstants.SPACE_M, right: CommonConstants.SPACE_M })
          .alignItems(VerticalAlign.Center)

          // 调用 SettingItem 子组件，传入不同标题与行首图标
          // 做题记录 / 我的证书：项目4 留到现在的死占位，本任务正式接活（走 mineStack）
          // 每行自带行顶发丝线，所以第一行也画——正好把它和上面的字号行分开
          // 图标色按 iOS 设置页的语义习惯分配（收藏=橙、记录=蓝、错题=红、证书=绿、关于=灰），纯展示参数
          SettingItem({ title: '我的收藏', icon: 'sys.symbol.star', iconColor: CommonConstants.COLOR_WARN })
          SettingItem({
            title: '做题记录',
            icon: 'sys.symbol.list_bullet',
            iconColor: CommonConstants.COLOR_PRIMARY,
            onTap: () => {
              this.mineStack.pushPathByName(RouteConstants.ATTEMPT_RECORD, null)
            }
          })
          SettingItem({ title: '错题本', icon: 'sys.symbol.xmark_circle', iconColor: CommonConstants.COLOR_ERROR })
          SettingItem({
            title: '我的证书',
            icon: 'sys.symbol.medal',
            iconColor: CommonConstants.COLOR_SUCCESS,
            onTap: () => {
              this.mineStack.pushPathByName(RouteConstants.CERTIFICATE, null)
            }
          })
          SettingItem({ title: '关于我们', icon: 'sys.symbol.info_circle', iconColor: CommonConstants.COLOR_TEXT_HINT })
        }
        .width('100%')
        .backgroundColor(CommonConstants.COLOR_BG_CARD)        // 分组白卡
        .borderRadius(CommonConstants.RADIUS_CARD)             // 圆角 16
        .clip(true)                                            // 发丝线与圆角不打架
        .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
        .margin({ top: CommonConstants.SPACE_L })          // 与用户卡片间距 24

        // ===== 弹性空白 =====
        // Blank() 占满剩余空间，把退出按钮推到屏幕底部
        Blank()

        // ===== 退出登录按钮 =====
        // iOS 的"破坏性操作"口径：白底 + 红字，不描边、不填充警示色
        Button('退出登录')
          .width('100%')
          .height(CommonConstants.BTN_HEIGHT)
          .type(ButtonType.Capsule)
          .backgroundColor(CommonConstants.COLOR_BG_CARD)   // 白底（iOS 分组卡同款）
          .fontColor(CommonConstants.COLOR_ERROR)           // 红色字
          .fontSize(CommonConstants.FONT_BODY)
          .fontWeight(FontWeight.Medium)
          .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
          .onClick(() => {
            // 先清登录态（内存+运行态立即生效，磁盘异步清理），再清根栈回登录页
            SessionManager.logout()
            // 导航留在 View 层：清空根栈，栈空后显示 Navigation 的内容页，即登录页——登出闭环
            this.pageStack.clear()
          })
      }
      .width('100%')
      .height('100%')                                       // 占满全屏
      .backgroundColor(CommonConstants.COLOR_BG_PAGE)        // 页面背景（iOS grouped）
      .padding(CommonConstants.SPACE_M)                      // 整体内边距 16
    }
    .navDestination(this.MineRouter)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}
