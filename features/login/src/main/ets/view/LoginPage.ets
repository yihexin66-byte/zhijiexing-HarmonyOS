// 登录/注册页（View 层）— 实训 8-4 协作卡 E 还原 sm；实训 8-5 协作卡 F 增加 md / lg
// 【只换外观、不动逻辑】零业务逻辑不变，全部委托 LoginViewModel：
//   username/password/confirmPwd/isReg/errorMessage/loading 读写、submit()、
//   session.loggedIn 三入口进主页（aboutToAppear / @Monitor / submit 兜底）与 replacePathByName 原样保留；
//   登录 ⇄ 注册切换仍由 viewModel.isReg 驱动条件渲染（触点从底部文字改为顶部页签，赋值语句不变）。
// 视觉口径（P01 sm）：整页背景 bg_login_portrait（backgroundImage，Cover）；Logo ic_app；
//   用户名/密码/确认密码用 ZtInput（密码框 password:true，错误提示走 errorText）；
//   主按钮 ZtButton 主要样式通栏，提交中用 loading。
// 【8-5 卡F】断点只读，品牌区 / 表单主体 / 底部提示抽 @Builder 三档共用：
//   md：顶部品牌横幅（竖版背景图，品牌居中），下方 400 宽表单居中，底部提示贴底，页面底色 bg_card；
//   lg：横屏左右两半——左侧品牌（标识 80、名称 32、副题 17，左边距 72，垂直居中），
//       右侧 452 宽白色表单卡（内边距 36、圆角 24，顶部标题"欢迎回来"，提示在卡内），整页 bg_login_landscape；
//   sm 外观与 8-4 完全一致（红线）。
import { SessionManager, SessionUser, ZtInput, ZtButton, ButtonKind, Typography,
  BreakpointState, BreakpointSystem, Breakpoints } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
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

  // 断点（只读）：8-5 卡F md 品牌横幅 + 居中表单，lg 左右两半；sm 保持 8-4 外观
  @Local bp: BreakpointState = BreakpointSystem.getState()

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

  /**
   * 登录 ⇄ 注册页签（P01 分段控件外观）：选中白底胶囊 + 主文字色，未选次文字色；
   * 切换赋值与原底部文字入口完全一致（isReg 取反 + 清错误提示）
   */
  @Builder
  segTab(label: string, selected: boolean, onSwitch: () => void) {
    Text(label)
      .fontSize(Typography.BODY_STEM)
      .fontWeight(selected ? FontWeight.Bold : FontWeight.Regular)
      .fontColor(selected ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
      .textAlign(TextAlign.Center)
      .height('100%')
      .layoutWeight(1)
      .borderRadius($r('app.float.radius_pill'))
      .backgroundColor(selected ? $r('app.color.bg_card') : Color.Transparent)
      .shadow({ radius: selected ? 8 : 0, color: $r('app.color.line_divider'), offsetX: 0, offsetY: selected ? 2 : 0 })
      .onClick(() => {
        onSwitch()
      })
  }

  /**
   * 品牌区（三档共用）：sm 左对齐压背景图；md 横幅内居中；lg 左半垂直居中（标识 80 / 名称 32 / 副题 17）
   * centered 只决定文字对齐（容器负责整体摆放），属布局期静态参数
   */
  @Builder
  brandBlock(centered: boolean) {
    Image($r('app.media.ic_app'))
      .width(this.bp.pick(76, 76, 80))
      .height(this.bp.pick(76, 76, 80))
      .borderRadius(20)
      .objectFit(ImageFit.Cover)
      .margin({ top: this.bp.pick(96, 0, 0) })

    Text('智解星')
      .fontSize(this.bp.pick(Typography.DISPLAY, Typography.DISPLAY, 32))
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.text_primary'))
      .width('100%')
      .textAlign(centered ? TextAlign.Center : TextAlign.Start)
      .margin({ top: 20 })

    Text('鸿蒙认证 · 模拟考试')
      .fontSize(this.bp.pick(Typography.BODY, Typography.BODY, 17))
      .fontColor($r('app.color.text_secondary'))
      .width('100%')
      .textAlign(centered ? TextAlign.Center : TextAlign.Start)
      .margin({ top: 6 })
  }

  /**
   * 表单主体（三档共用）：分段切换 + 输入组 + 提交按钮；
   * 登录 / 注册切换、校验提示、submit 与兜底跳转逻辑一字未动
   */
  @Builder
  formBody() {
    // ===== 登录 / 注册 分段页签（切换行为 = 原底部文字入口） =====
    Row({ space: 4 }) {
      this.segTab('登录', !this.viewModel.isReg, () => {
        if (this.viewModel.isReg) {
          this.viewModel.isReg = !this.viewModel.isReg
          this.viewModel.errorMessage = ''
        }
      })
      this.segTab('注册', this.viewModel.isReg, () => {
        if (!this.viewModel.isReg) {
          this.viewModel.isReg = !this.viewModel.isReg
          this.viewModel.errorMessage = ''
        }
      })
    }
    .width('100%')
    .height(44)
    .padding(4)
    .borderRadius($r('app.float.radius_pill'))
    .backgroundColor($r('app.color.bg_secondary'))
    // sm 距品牌区 36；md / lg 由容器（横幅下方留白 / 卡片标题间距）负责
    .margin({ top: this.bp.pick(36, 0, 0) })

    // ===== 表单区：ZtInput 独立字段卡（按稿不再套分组白卡） =====
    ZtInput({
      text: this.viewModel.username,
      placeholder: '请输入用户名',
      icon: $r('app.media.ic_user'),
      onChange: (value: string) => {
        this.viewModel.username = value
      }
    })
      .margin({ top: 20 })

    ZtInput({
      text: this.viewModel.password,
      placeholder: '请输入密码',
      icon: $r('app.media.ic_lock'),
      password: true,
      // 登录态的错误提示走 errorText（注册态挂在确认密码框下，与 P01 注册画板一致）
      errorText: this.viewModel.isReg ? '' : this.viewModel.errorMessage,
      onChange: (value: string) => {
        this.viewModel.password = value
      }
    })
      .margin({ top: 16 })

    // 注册态才出现的确认密码框（条件渲染由 isReg 驱动，逻辑不变）
    if (this.viewModel.isReg) {
      ZtInput({
        text: this.viewModel.confirmPwd,
        placeholder: '请再次输入密码',
        icon: $r('app.media.ic_lock'),
        password: true,
        errorText: this.viewModel.errorMessage,
        onChange: (value: string) => {
          this.viewModel.confirmPwd = value
        }
      })
        .margin({ top: 16 })
    }

    // 主按钮：ZtButton 主要样式通栏；提交中 loading；submit 与兜底跳转逻辑不变
    ZtButton({
      text: this.viewModel.isReg ? '注册并登录' : '登录',
      kind: ButtonKind.PRIMARY,
      fullWidth: true,
      loading: this.viewModel.loading,
      onTap: async () => {
        // View 不做业务判断，只转发事件、消费结果。
        // 正常路径：submit 内部 SessionManager.save() 点亮 session.loggedIn，
        //          @Monitor 应声跳转；这里这一句是给"灯本来就亮着"的场景兜底。
        // tryEnterMain 幂等，不会和 @Monitor 抢着压两遍主页。
        const result: Result<LoginResponseModel> = await this.viewModel.submit()
        if (result.ok) {
          this.tryEnterMain()
        }
      }
    })
      .margin({ top: 28 })
  }

  /**
   * 底部提示（三档共用，P01 静态文案；切换入口已上移到分段页签）：
   * sm / md 贴底（距底 24），lg 在表单卡内（卡片内边距已含底缘留白）
   */
  @Builder
  bottomTip() {
    Text(this.viewModel.isReg ? '已有账号？点上方“登录”切换' : '还没有账号？点上方“注册”创建')
      .fontSize(Typography.BODY_SMALL)
      .fontColor($r('app.color.text_secondary'))
      .width('100%')
      .textAlign(TextAlign.Center)
      .margin({ bottom: this.bp.pick(24, 24, 0) })
  }

  build() {
    NavDestination() {
      if (this.bp.current === Breakpoints.LG) {
        // ========== lg（卡F）：横屏左右两半，整页横版背景 ==========
        Row() {
          // 左半品牌：左边距 72，垂直居中
          Column() {
            this.brandBlock(false)
          }
          .layoutWeight(1)
          .height('100%')
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Center)
          .padding({ left: 72 })

          // 右半 452 宽白色表单卡：内边距 36、圆角 24，标题"欢迎回来"，提示在卡内
          Column({ space: 20 }) {
            Text('欢迎回来')
              .fontSize(Typography.TITLE_1)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .width('100%')
            this.formBody()
            this.bottomTip()
          }
          .width(452)
          .padding(36)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(24)
          .margin({ right: 72 })
        }
        .width('100%')
        .height('100%')
        .alignItems(VerticalAlign.Center)
        .backgroundImage($r('app.media.bg_login_landscape'))
        .backgroundImageSize(ImageSize.Cover)
      } else if (this.bp.current === Breakpoints.MD) {
        // ========== md（卡F）：顶部品牌横幅 + 400 宽表单居中 + 提示贴底，页面底色 bg_card ==========
        Column() {
          Column() {
            this.brandBlock(true)
          }
          .width('100%')
          .height(300)
          .alignItems(HorizontalAlign.Center)
          .justifyContent(FlexAlign.Center)
          .backgroundImage($r('app.media.bg_login_portrait'))
          .backgroundImageSize(ImageSize.Cover)

          Column() {
            this.formBody()
          }
          .width(400)
          .margin({ top: 32 })

          Blank()

          this.bottomTip()
        }
        .width('100%')
        .height('100%')
        .alignItems(HorizontalAlign.Center)
        .backgroundColor($r('app.color.bg_card'))
      } else {
        // ========== sm：8-4 外观原样（左对齐品牌区压竖版背景图） ==========
        Column() {
          this.brandBlock(false)
          this.formBody()

          Blank()

          this.bottomTip()
        }
        .width('100%')
        .height('100%')
        .padding({ left: 24, right: 24 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
        // 整页背景图（统一约束第 4 条：铺满背景用 backgroundImage，不叠 Image）
        .backgroundImage($r('app.media.bg_login_portrait'))
        .backgroundImageSize(ImageSize.Cover)
      }
    }
    .hideTitleBar(true)
  }
}

// 系统路由表入口：RouteConstants.LOGIN
// route_map.json 的 buildFunction 指向这里，跳转方只认路由名，不需要 import 本页面
@Builder
export function LoginPageBuilder() {
  LoginPage()
}
