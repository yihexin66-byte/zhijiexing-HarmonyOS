// 登录/注册页（View 层）：零业务逻辑，全部委托 LoginViewModel
// 视觉口径：iOS 科技风 —— 分组白卡装字段、行间发丝线、图标走"浅底圆角块 + 主色符号"，主按钮蓝→靛渐变胶囊
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { SessionManager, SessionUser } from '@zhititong/common'
import { Result } from '@zhititong/common'
import { LoginResponseModel } from '../model/LoginResponseModel'
import { LoginViewModel } from '../viewModel/LoginViewModel'

@ComponentV2
export struct LoginPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel 实例：页面所有状态都在它身上
  @Local viewModel: LoginViewModel = new LoginViewModel()

  // 连上全局会话：恢复会话（冷启动）与登录成功（手动）都会点亮 session.loggedIn 这盏灯
  @Local session: SessionUser = SessionManager.getUser()

  // 冷启动：loadFromDisk 先于页面构建时灯早已亮，aboutToAppear 补查一次
  aboutToAppear(): void {
    this.tryEnterMain()
  }

  // 手动登录成功：灯在页面存续期间亮起，@Monitor 应声而动
  @Monitor('session.loggedIn')
  onLoggedIn(): void {
    this.tryEnterMain()
  }

  /**
   * 进入主页的唯一出口：三个入口共用，靠"栈顶已是主页"这道闸门保证幂等
   *   - aboutToAppear：冷启动 loadFromDisk 先于页面构建时点亮（灯比页面早）
   *   - @Monitor     ：登录成功让灯在页面存续期间亮起（灯比页面晚）
   *   - submit 返回后：灯本来就亮着（从主页按返回键退回登录页再登录），
   *                    @Monitor 见不到 false→true 的跳变，只能由这条兜底
   * @Monitor 只对"变化"敏感，对"已经是 true"无感——这就是回退后登录进不去主页的根因。
   */
  private tryEnterMain(): void {
    if (!this.session.loggedIn) {
      return
    }
    const names: string[] = this.pageStack.getAllPathName()
    const top: string = names.length > 0 ? names[names.length - 1] : ''
    if (top === RouteConstants.MAIN) {
      return
    }
    this.pageStack.replacePathByName(RouteConstants.MAIN, null)
  }

  // 字段行左侧的图标块：iOS 设置页口径 —— 主色浅底圆角方块 + 主色系统符号（零素材依赖）
  @Builder
  fieldIcon(symbol: string) {
    Column() {
      SymbolGlyph($r(symbol))
        .fontSize(16)
        .fontColor([CommonConstants.COLOR_PRIMARY])
    }
    .width(28)
    .height(28)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT)   // 主色浅底
    .borderRadius(CommonConstants.RADIUS_CHIP)             // 小方块圆角 8
    .margin({ right: CommonConstants.SPACE_M })            // 与输入文字间距 16
  }

  build() {
    NavDestination() {
      Column() {
        // ===== 上部 Logo 区（iOS：App 图标 + largeTitle + 一行副标题） =====
        Column() {
          // 图标直接成"App 图标"，用圆角 20 + 冷色辉光，不再套浅色底框
          Image($r('app.media.ic_app'))
            .width(76)
            .height(76)
            .borderRadius(20)
            .objectFit(ImageFit.Cover)
            .shadow({ radius: 20, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 8 })

          Text(this.viewModel.isReg ? '注册智题通账号' : '欢迎使用智题通')
            .fontSize(CommonConstants.FONT_TITLE)            // 字号 30 = iOS largeTitle
            .fontWeight(FontWeight.Bold)
            .fontColor(CommonConstants.COLOR_TEXT_MAIN)
            .margin({ top: CommonConstants.SPACE_M })

          // 副标题：静态文案，说明产品定位（不涉及任何状态）
          Text('鸿蒙认证 · 课程刷题 · 在线考试')
            .fontSize(CommonConstants.FONT_BODY)             // 字号 16 = iOS body
            .fontColor(CommonConstants.COLOR_TEXT_SUB)
            .margin({ top: 6 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ top: CommonConstants.SPACE_XL })

        // ===== 下部表单区 =====
        // 字段版式（iOS grouped）：外层一张白卡承载所有字段，字段行自身透明无边框，
        // 行与行之间用发丝线（左端不缩进，因为图标块已经起了内容边界）；
        // 内部 TextInput 透明无边框，左侧放系统符号图标块（ArkUI 的 TextInput 没有 prefixIcon，只能这样组合）
        Column() {
          Row() {
            this.fieldIcon('sys.symbol.person')

            TextInput({ placeholder: '请输入用户名', text: this.viewModel.username })
              .fontSize(CommonConstants.FONT_BODY)
              .backgroundColor(Color.Transparent)            // 底色交给外层白卡，避免双层胶囊
              .placeholderColor(CommonConstants.COLOR_TEXT_HINT)
              .layoutWeight(1)                               // 占满图标之外的剩余宽度
              .onChange((value: string) => {
                this.viewModel.username = value
              })
          }
          .width('100%')
          .height(CommonConstants.BTN_HEIGHT)
          .padding({ left: CommonConstants.SPACE_M, right: CommonConstants.SPACE_M })
          .alignItems(VerticalAlign.Center)

          Divider()
            .color(CommonConstants.COLOR_HAIRLINE)           // 发丝线
            .strokeWidth(1)
            .margin({ left: CommonConstants.SPACE_M })

          Row() {
            this.fieldIcon('sys.symbol.lock')

            TextInput({ placeholder: '请输入密码', text: this.viewModel.password })
              .fontSize(CommonConstants.FONT_BODY)
              .backgroundColor(Color.Transparent)
              .placeholderColor(CommonConstants.COLOR_TEXT_HINT)
              .type(InputType.Password)
              .layoutWeight(1)
              .onChange((value: string) => {
                this.viewModel.password = value
              })
          }
          .width('100%')
          .height(CommonConstants.BTN_HEIGHT)
          .padding({ left: CommonConstants.SPACE_M, right: CommonConstants.SPACE_M })
          .alignItems(VerticalAlign.Center)

          // 注册态才出现的确认密码框（条件渲染由 isReg 驱动）
          if (this.viewModel.isReg) {
            Divider()
              .color(CommonConstants.COLOR_HAIRLINE)
              .strokeWidth(1)
              .margin({ left: CommonConstants.SPACE_M })

            Row() {
              this.fieldIcon('sys.symbol.lock')

              TextInput({ placeholder: '请再次输入密码', text: this.viewModel.confirmPwd })
                .fontSize(CommonConstants.FONT_BODY)
                .backgroundColor(Color.Transparent)
                .placeholderColor(CommonConstants.COLOR_TEXT_HINT)
                .type(InputType.Password)
                .layoutWeight(1)
                .onChange((value: string) => {
                  this.viewModel.confirmPwd = value
                })
            }
            .width('100%')
            .height(CommonConstants.BTN_HEIGHT)
            .padding({ left: CommonConstants.SPACE_M, right: CommonConstants.SPACE_M })
            .alignItems(VerticalAlign.Center)
          }
        }
        .width('90%')
        .backgroundColor(CommonConstants.COLOR_BG_CARD)      // 分组白卡
        .borderRadius(CommonConstants.RADIUS_CARD)           // 圆角 16
        .clip(true)                                          // 发丝线不溢出圆角
        .padding({ top: CommonConstants.SPACE_XS, bottom: CommonConstants.SPACE_XS })
        .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
        .margin({ top: CommonConstants.SPACE_XL })

        // 错误提示区（errorMessage 非空才渲染）
        if (this.viewModel.errorMessage !== '') {
          Text(this.viewModel.errorMessage)
            .fontSize(CommonConstants.FONT_CAPTION)
            .fontColor(CommonConstants.COLOR_ERROR)
            .width('90%')
            .margin({ top: CommonConstants.SPACE_M })
        }

        // 登录/注册主按钮：iOS 科技风的蓝→靛对角渐变胶囊（与交卷/重刷按钮同一套渐变令牌）
        Button(this.viewModel.loading
          ? '请稍候...'
          : (this.viewModel.isReg ? '注册' : '登录'))
          .type(ButtonType.Capsule)
          .width('90%')
          .height(CommonConstants.BTN_HEIGHT)
          .linearGradient({
            angle: 135,
            colors: [[CommonConstants.GRADIENT_START, 0], [CommonConstants.GRADIENT_END, 1]]
          })
          .fontColor($r('app.color.text_on_primary'))
          .fontSize(CommonConstants.FONT_BODY)
          .fontWeight(FontWeight.Medium)
          .shadow({ radius: 16, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 6 })
          .margin({ top: CommonConstants.SPACE_L })
          .enabled(!this.viewModel.loading)
          .onClick(async () => {
            // View 不做业务判断，只转发事件、消费结果。
            // 正常路径：submit 内部 SessionManager.save() 点亮 session.loggedIn，
            //          @Monitor 应声跳转；这里这一句是给"灯本来就亮着"的场景兜底。
            // tryEnterMain 幂等，不会和 @Monitor 抢着压两遍主页。
            const result: Result<LoginResponseModel> = await this.viewModel.submit()
            if (result.ok) {
              this.tryEnterMain()
            }
          })

        // 登录/注册切换（iOS footer 文案口径：灰字说明 + 主色动作词）
        Row({ space: 4 }) {
          Text(this.viewModel.isReg ? '已有账号？' : '没有账号？')
            .fontSize(CommonConstants.FONT_CAPTION)
            .fontColor(CommonConstants.COLOR_TEXT_SUB)
          Text(this.viewModel.isReg ? '返回登录' : '立即注册')
            .fontSize(CommonConstants.FONT_CAPTION)
            .fontWeight(FontWeight.Medium)
            .fontColor(CommonConstants.COLOR_PRIMARY)
            .onClick(() => {
              this.viewModel.isReg = !this.viewModel.isReg
              this.viewModel.errorMessage = ''
            })
        }
        .margin({ top: CommonConstants.SPACE_L })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(CommonConstants.COLOR_BG_PAGE)
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Center)
    }
    .hideTitleBar(true)
  }
}
