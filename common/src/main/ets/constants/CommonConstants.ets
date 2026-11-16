// 通用常量类：集中管理颜色、字号、间距，避免魔法数散落各页面（DRY 伏笔）
// 配色口径：iOS 科技风 —— 取 iOS 系统色板（systemBlue / systemGroupedBackground / separator / systemFill），
// 版式走"分组列表 + 大标题 + 毛玻璃"，质感上叠加蓝→靛渐变与冷色辉光，做出科技调。
// 注意：常量名一个都没动（测试用例按符号名断言），只换了取值；新增项一律追加在末尾。
export class CommonConstants {
  // 颜色：指向设计令牌（common/resources），类型由 string 改为 ResourceColor
  static readonly COLOR_PRIMARY: ResourceColor = $r('app.color.brand_primary')     // 主色
  static readonly COLOR_TEXT_MAIN: ResourceColor = $r('app.color.text_primary')    // 主文本
  static readonly COLOR_TEXT_SUB: ResourceColor = $r('app.color.text_secondary')   // 次文本
  static readonly COLOR_TEXT_HINT: ResourceColor = $r('app.color.text_tertiary')   // 提示文本
  static readonly COLOR_BG_PAGE: ResourceColor = $r('app.color.bg_page')           // 页面背景
  static readonly COLOR_SUCCESS: ResourceColor = $r('app.color.status_success')    // 成功 / 正确
  static readonly COLOR_ERROR: ResourceColor = $r('app.color.status_error')        // 失败 / 错误
  static readonly COLOR_WARN: ResourceColor = $r('app.color.status_warning')       // 提醒 / 倒计时
  // 卡片白底、主色浅底与分割线：与上面 8 个同源指向设计令牌，深色自动跟随
  static readonly COLOR_BG_CARD: ResourceColor = $r('app.color.bg_card')              // 卡片/次级按钮底色
  static readonly COLOR_PRIMARY_SOFT: ResourceColor = $r('app.color.brand_primary_soft') // 主色浅底（选中、标签）
  static readonly COLOR_DIVIDER: ResourceColor = $r('app.color.line_divider')         // 1vp 分割线/描边
  // 语义色浅底：状态标签用浅底填充 + 同色系文字（iOS 的 badge 做法）
  static readonly COLOR_SUCCESS_SOFT: ResourceColor = $r('app.color.status_success_soft') // 成功浅底（通过、答对）
  static readonly COLOR_WARN_SOFT: ResourceColor = $r('app.color.status_warning_soft')    // 警告浅底（存疑、倒计时）
  static readonly COLOR_ERROR_SOFT: ResourceColor = $r('app.color.status_error_soft')     // 失败浅底（未通过、答错）
  static readonly COLOR_BG_SUBTLE: ResourceColor = $r('app.color.bg_secondary')       // 中性浅底（未答、次级按钮）
  // 渐变（提交/登录按钮、首页 hero）：蓝 → 靛，iOS 科技风的主渐变
  static readonly GRADIENT_START: ResourceColor = $r('app.color.gradient_start')
  static readonly GRADIENT_END: ResourceColor = $r('app.color.gradient_end')
  // 圆角（vp）：iOS 连续曲率刻度 —— 分组卡 16、内嵌块 12、标签 8、主按钮走胶囊
  static readonly RADIUS_CARD: number = 16               // 卡片 = iOS 分组列表容器圆角
  static readonly RADIUS_FIELD: number = 12              // 输入框 = iOS 内嵌字段圆角
  static readonly RADIUS_CELL: number = 12               // 答题卡格 / 内嵌小块
  static readonly RADIUS_CHIP: number = 8                // 标签 / 徽标
  // 字号：iOS 文字层级 largeTitle 30 / title2 20 / body 16 / footnote 13
  static readonly FONT_TITLE: number = 30
  static readonly FONT_SUBTITLE: number = 20
  static readonly FONT_BODY: number = 16
  static readonly FONT_CAPTION: number = 13
  // 尺寸
  static readonly BTN_HEIGHT: number = 50
  static readonly SPACE_M: number = 16
  static readonly SPACE_L: number = 24
  // 以下为质感补齐项（只做视觉：卡片冷色辉光 + 输入框浅底，不引入新的布局尺寸）
  static readonly COLOR_CARD_SHADOW: ResourceColor = $r('app.color.card_shadow') // 卡片投影：8% 不透明度的冷蓝辉光
  static readonly COLOR_BG_FIELD: ResourceColor = $r('app.color.bg_secondary')   // 输入框容器底色
  // ===== iOS 科技风新增令牌（全部为追加，未改名、未删除；取值迁入 resources 同名令牌）=====
  static readonly COLOR_ACCENT_INDIGO: ResourceColor = $r('app.color.accent_indigo') // 辅助强调（高级标签、次级图标）
  static readonly COLOR_ACCENT_CYAN: ResourceColor = $r('app.color.accent_cyan')     // 科技青（进度、点缀）
  static readonly COLOR_HERO_DEEP: ResourceColor = $r('app.color.hero_deep')         // hero 深底：渐变之下的深蓝，撑起"科技"氛围
  static readonly COLOR_TEXT_ON_DARK: ResourceColor = $r('app.color.text_on_primary') // 深底之上的文字
  static readonly COLOR_TEXT_ON_DARK_SUB: ResourceColor = $r('app.color.text_on_dark_sub') // 深底之上的次级文字（淡蓝白）
  static readonly COLOR_BG_GLASS: ResourceColor = $r('app.color.bg_glass')           // 毛玻璃白（72% 不透明白，配 BlurStyle 用）
  static readonly COLOR_HAIRLINE: ResourceColor = $r('app.color.line_divider')       // 发丝分隔线：分组列表行与行之间
  static readonly COLOR_INDIGO_SOFT: ResourceColor = $r('app.color.indigo_soft')     // 靛色浅底（高级标签底）
  static readonly COLOR_CYAN_SOFT: ResourceColor = $r('app.color.cyan_soft')         // 科技青浅底（分类、图标块底）
  static readonly RADIUS_PILL: number = 25                // 胶囊：主按钮 = BTN_HEIGHT / 2
  static readonly SPACE_XS: number = 8                    // iOS 列表行内小间距
  static readonly SPACE_XL: number = 32                   // hero 区外边距
  // ===== 首页 hero 降饱和三档（追加；原 GRADIENT_* 仍被按钮/图标块共用，不动它们的值）=====
  // 高饱和蓝紫在整页白卡里是唯一的重色块，看着像贴上去的；换成接近底色的高亮度浅蓝紫，
  // 色相关系（蓝→靛）保留，饱和度让给"页面只有一处强调"这条 iOS 口径
  static readonly COLOR_HERO_SOFT_START: ResourceColor = $r('app.color.hero_soft_start') // hero 浅渐变起点
  static readonly COLOR_HERO_SOFT_MID: ResourceColor = $r('app.color.hero_soft_mid')     // hero 浅渐变中段：蓝靛之间，避免平涂
  static readonly COLOR_HERO_SOFT_END: ResourceColor = $r('app.color.hero_soft_end')     // hero 浅渐变终点
}
