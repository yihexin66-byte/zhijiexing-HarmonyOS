/**
 * HomePage — 首页组件（View 层）
 *
 * 【作用】
 *   展示顶部轮播图 + 推荐试卷列表，作为 MainPage 第一个 Tab 的内容。
 *   被 MainPage.ets 通过 import 引入，放在 TabContent 中调用。
 *
 * 【架构位置】
 *   features/home/view/ 目录 → 无 @Entry，不是路由页面，而是可复用组件
 *   被 pages/MainPage.ets import 后调用：HomePage()
 *
 * 【分层职责（View 层）】
 *   零业务判断：轮播数据、推荐试卷、角标文案与颜色全部来自 HomeViewModel；
 *   事件只转发：点击卡片 → 转发给 viewModel 取路由参数 → 导航 push 留在本层；
 *   状态持有：用 @Local 持有 viewModel 实例，@Trace 字段变更自动刷新 UI。
 *
 * 【关键概念】
 *   @ComponentV2 : 声明组件（不加 @Entry 就不是页面，只是组件）
 *   @Local       : 组件内部持有的状态（这里是 ViewModel 实例）
 *   @Param       : 父组件传入的参数（类似 React 的 props）
 *   ForEach      : 循环渲染，遍历数组为每个元素生成 UI
 *   $r()         : 引用资源文件（图片等）—— 本层不再写死，由 ViewModel 提供
 */
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { SessionManager, SessionUser } from '@zhititong/common'
import { BannerModel, RecommendedPaperItem } from '../model/BannerModel'
import { HomeViewModel } from '../viewModel/HomeViewModel'

// ===== 试卷列表行子组件 =====
// 作用：分组列表里的一行（图标块、试卷名、等级标签、题目数、成绩角标）
// 注意：没有 export，所以只能在 HomePage.ets 内部使用
// 版式（iOS 科技风）：白卡与投影由父层分组容器统一给，行内只有内容 + 底部发丝分隔线（最后一行不画）
@ComponentV2
struct PaperCard {
  @Param @Require item: RecommendedPaperItem
  // 成绩角标颜色：展示规则由 ViewModel 计算，View 只做取值渲染
  @Param @Require scoreColor: ResourceColor
  // 点击回调：子组件不碰导航栈，只把"被点击"这个事件上抛给 HomePage 处理
  @Param @Require onCardClick: () => void
  // 是否分组列表最后一行：只决定要不要画发丝线，纯视觉、不涉及业务
  @Param @Require isLastRow: boolean

  build() {
    Column() {
      // ===== 行内容：左图标块 → 中三行信息 → 右分数徽章 =====
      Row() {
        // ===== 最左：图标块 =====
        // iOS 风格：主色浅底圆角方块 + 系统符号（SymbolGlyph 走系统符号库，不需要额外图标素材）
        Column() {
          SymbolGlyph($r('sys.symbol.doc_text'))
            .fontSize(22)
            .fontColor([CommonConstants.COLOR_PRIMARY])   // 符号着色：fontColor 收数组（支持分层符号）
        }
        .width(44)
        .height(44)
        .justifyContent(FlexAlign.Center)                 // 图标垂直居中
        .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT) // 主色浅底
        .borderRadius(CommonConstants.RADIUS_CELL)        // 内嵌小块圆角 12

        // ===== 中间：试卷信息（三行） =====
        Column({ space: 6 }) {
          // 第一行：试卷名
          // 长卷名（如"HarmonyOS 应用开发者高级认证（模拟卷）"）在单行下必然被省略号截断，
          // iOS 列表的做法是允许标题两行折行，所以放开到 maxLines(2) 并给固定行高
          Text(this.item.paper.paperName)
            .fontSize(CommonConstants.FONT_BODY)           // 字号 16 = iOS body
            .fontWeight(FontWeight.Medium)                 // iOS 列表行标题用中等字重，不用 Bold
            .fontColor(CommonConstants.COLOR_TEXT_MAIN)     // 主文本色
            .lineHeight(22)                                 // 两行时行距稳定
            .maxLines(2)                                    // 最多两行，不再一行截断
            .wordBreak(WordBreak.BREAK_WORD)                // 中英文混排按词断行，避免"高级认/证"这类断法
            .width('100%')                                  // 占满中间列宽

          // 第二行：等级标签（浅底填充）+ 分类名
          Row({ space: 8 }) {
            // 等级标签：iOS badge 做法 = 同色系浅底 + 主色文字，不描边
            Text(this.item.paper.levelName)
              .fontSize(CommonConstants.FONT_CAPTION)       // 字号 13 = iOS footnote
              .fontColor(CommonConstants.COLOR_PRIMARY)     // 主色
              .backgroundColor(CommonConstants.COLOR_PRIMARY_SOFT) // 浅底
              .borderRadius(CommonConstants.RADIUS_CHIP)    // 标签圆角 8
              .padding({ left: 8, right: 8, top: 2, bottom: 2 }) // 内边距

            // 分类名：来自试卷本身的数据，只做展示、不可点（不新增跳转）
            Text(this.item.paper.categoryName)
              .fontSize(CommonConstants.FONT_CAPTION)
              .fontColor(CommonConstants.COLOR_TEXT_HINT)   // 提示文本色
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)                 // 垂直居中

          // 第三行：题目数 · 时长 · 及格分（文字说明）
          Text(`共 ${this.item.paper.questionCount} 题 · ${this.item.paper.duration} 分钟 · 及格 ${this.item.paper.passScore} 分`)
            .fontSize(CommonConstants.FONT_CAPTION)           // 字号 13
            .fontColor(CommonConstants.COLOR_TEXT_SUB)        // 次文本色
        }
        .layoutWeight(1)                                      // 中间列占满剩余空间
        .alignItems(HorizontalAlign.Start)                    // 左对齐

        // ===== 右侧：成绩角标 =====
        // 文案（最好 x 分 / 未考）与"是否考过"均由 ViewModel 派生，View 层不做业务判断
        // 底色按 ViewModel 给出的 hasScore 取浅底（考过=成功浅底，未考=中性浅底），文字色仍用 scoreColor
        Text(this.item.scoreText)
          .fontSize(CommonConstants.FONT_CAPTION)
          .fontColor(this.scoreColor)
          .backgroundColor(this.item.hasScore
            ? CommonConstants.COLOR_SUCCESS_SOFT              // 成功浅底
            : CommonConstants.COLOR_BG_SUBTLE)                // 中性浅底
          .borderRadius(CommonConstants.RADIUS_CHIP)        // 标签圆角 8
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
      }
      .width('100%')
      .padding(CommonConstants.SPACE_M)                       // 行内边距 16
      .alignItems(VerticalAlign.Center)                       // iOS 列表行：内容垂直居中
      .onClick(() => {
        // 事件只转发：把点击事件上抛，导航动作由 HomePage 统一执行
        this.onCardClick()
      })

      // ===== 发丝分隔线：左端缩进到文字起笔处（行内边距 16 + 图标 44 = 60）=====
      if (!this.isLastRow) {
        Divider()
          .color(CommonConstants.COLOR_HAIRLINE)            // 发丝线
          .strokeWidth(1)
          .margin({ left: 60 })
      }
    }
    .width('100%')
  }
}

// ===== 首页主组件（导出给外部使用） =====
// export 是必须的！没有它 MainPage 就 import 不到
@ComponentV2
export struct HomePage {
  // 三级导航：Home 域自持子栈（本章 Home 域详情走根栈，子栈预留）
  @Provider('homeStack') homeStack: NavPathStack = new NavPathStack()

  // 沉浸式详情：跨层级直取根栈（EXAM_DETAIL 注册在 AppNavigation.RootRouter，
  // homeStack 的域内路由表为空，push 详情页会白屏——与考卷列表页 ExamPaperRow 一致）
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: HomeViewModel = new HomeViewModel()

  // 问候行用的用户名：直读运行态会话（与 MinePage 取的是同一个 SessionUser 实例）
  // 只做展示绑定，不判登录态、不触发任何请求——首页本来就是登录后才会进入的 Tab
  @Local sessionUser: SessionUser = SessionManager.getUser()

  // Home 域内路由注册（预留）
  @Builder
  HomeRouter(name: string, param: Object) {
  }

  // 进入页面时触发首屏数据加载（View 只负责触发，业务在 ViewModel 内完成）
  aboutToAppear(): void {
    this.viewModel.loadRecommendPapers()
  }

  build() {
    Navigation(this.homeStack) {
      // Scroll 包裹整个内容，列表超出屏幕高度时可以上下滚动
      Scroll() {
        // 纵向排列：渐变标题区 → 轮播区 → 推荐试卷分组列表
        Column({ space: CommonConstants.SPACE_L }) {          // 间距 24
          // ===== 顶部 hero（iOS 科技风：浅蓝紫渐变卡 + 大标题） =====
          // 问候行仍只把会话里的用户名拼进文案，不含任何业务判断
          Column({ space: 6 }) {
            Text(`你好，${this.sessionUser.username}`)
              .fontSize(CommonConstants.FONT_CAPTION)        // 字号 13 = iOS footnote
              .fontColor(CommonConstants.COLOR_TEXT_SUB)     // 浅底之上改用次文本灰（白字在 20% 浅蓝紫上对比只有 1.6:1）
              .width('100%')

            Text('首页')
              .fontSize(CommonConstants.FONT_TITLE)          // 字号 30 = iOS largeTitle
              .fontWeight(FontWeight.Bold)
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)    // 浅底之上用主文本色，标题仍是这一屏最重的字
              .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(CommonConstants.SPACE_L)                    // 内边距 24
          // 三段浅渐变（浅蓝 → 蓝靛 → 浅靛）：色相关系和原来一致，亮度抬到接近页面底色，
          // 让 hero 从"一块高饱和蓝紫"变成"带一点蓝的头部区"，中档不断开以免平涂
          .linearGradient({
            angle: 135,
            colors: [[CommonConstants.COLOR_HERO_SOFT_START, 0],
              [CommonConstants.COLOR_HERO_SOFT_MID, 0.55],
              [CommonConstants.COLOR_HERO_SOFT_END, 1]]
          })
          .borderRadius(CommonConstants.RADIUS_CARD)           // 卡片圆角 16
          // 投影收到和其它卡同一档（12/3）：辉光越强，这块色越像浮在页面之外
          .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })

          // ===== 顶部轮播区 =====
          // Swiper 轮播组件：自动播放多张图片
          Swiper() {
            // 轮播数据来自 viewModel.banners（BannerModel.image 为资源标识，渲染时用 $r() 解析）
            ForEach(this.viewModel.banners, (banner: BannerModel) => {
              Image($r(banner.image))
                .width('100%')
                .height(160)
                .objectFit(ImageFit.Cover)                      // 裁剪铺满
            }, (banner: BannerModel) => banner.id)              // 用唯一 id 做 key
          }
          .autoPlay(true)                                      // 自动播放
          .interval(3000)                                      // 3秒切换一次
          .indicator(true)                                     // 显示底部小圆点
          .height(160)
          .borderRadius(CommonConstants.RADIUS_CARD)           // 圆角 16
          .clip(true)                                          // 裁剪超出圆角的部分
          .borderWidth(1)                                      // 1vp 发丝描边（iOS 卡片边界）
          .borderColor(CommonConstants.COLOR_DIVIDER)          // 描边色

          // ===== 推荐试卷区 =====
          Column({ space: CommonConstants.SPACE_M }) {          // 间距 16
            Text('推荐试卷')
              .fontSize(CommonConstants.FONT_SUBTITLE)         // 字号 20 = iOS title2
              .fontWeight(FontWeight.Bold)
              .fontColor(CommonConstants.COLOR_TEXT_MAIN)
              .width('100%')

            // iOS 分组列表容器：一个白卡装下所有行，行间用发丝线，卡片本身给圆角 + 冷色辉光
            Column() {
              // ForEach 循环渲染：遍历 recommendPapers 数组，为每张试卷创建一个 PaperCard
              // 第一个参数：要遍历的数组（状态来自 ViewModel）
              // 第二个参数：对每个元素执行的回调，返回 UI（index 只用于"是不是最后一行"这条视觉规则）
              // 第三个参数：key 生成函数，用于 diff 优化，这里用试卷唯一 id
              ForEach(this.viewModel.recommendPapers, (item: RecommendedPaperItem, index: number) => {
                PaperCard({                                       // 向子组件传入参数 + 展示规则
                  item: item,
                  scoreColor: this.viewModel.getScoreColor(item),
                  isLastRow: index === this.viewModel.recommendPapers.length - 1,
                  onCardClick: () => {                            // 事件只转发：导航留在 View 层
                    // 沉浸式详情：push 到根栈，盖住底部 Tab（子栈路由表未注册该页面）
                    this.pageStack.pushPathByName(
                      this.viewModel.getExamDetailRoute(),
                      // 导航参数同样由 ViewModel 产出，View 不自行拼装业务参数
                      this.viewModel.getPaperRouteParam(item)
                    )
                  }
                })
              }, (item: RecommendedPaperItem) => item.paper.id)
            }
            .width('100%')
            .backgroundColor(CommonConstants.COLOR_BG_CARD)      // 分组卡白底
            .borderRadius(CommonConstants.RADIUS_CARD)           // 圆角 16
            .clip(true)                                          // 让发丝线不溢出圆角
            .shadow({ radius: 12, color: CommonConstants.COLOR_CARD_SHADOW, offsetX: 0, offsetY: 3 })
          }
          .width('100%')
        }
        // 内容不足一屏时靠顶排（Scroll 默认把矮于一屏的子内容垂直居中，会在标题上方留一大片空白）
        // minHeight 100% 让内容列至少撑满一屏，超出后照常滚动
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor(CommonConstants.COLOR_BG_PAGE)          // 页面背景色（iOS grouped）
      .padding(CommonConstants.SPACE_M)                        // 整体内边距 16
    }
    .navDestination(this.HomeRouter)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}
