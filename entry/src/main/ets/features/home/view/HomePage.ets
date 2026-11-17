/**
 * HomePage — 首页组件（View 层）— 实训 8-4 协作卡 D，按设计稿 P03 手机 sm 还原
 *
 * 【只换外观、不动逻辑】
 *   零业务判断不变：推荐试卷数据与派生态（hasScore/scoreText）仍来自 HomeViewModel；
 *   点击卡片 → push 答题页：目标栈（@Consumer pageStack 根栈）、路由名与参数
 *   （viewModel.getExamDetailRoute / getPaperRouteParam）原样保留；
 *   aboutToAppear → loadRecommendPapers 加载时机不变；homeStack/HomeRouter 域根结构不变。
 *   Banner 按稿改为 6 张设计稿位图 banner_01_cert ~ banner_06_checkin + 叠加文字，保留自动播放；
 *   viewModel.banners（旧占位 3 图）不再被 View 消费，VM 代码未动。
 *   元素一律使用 common 组件：PaperSummaryCard。PaperCard.ets 不再引用（不删除）。
 *   拿不准：P03 仅第 1 帧叠加文案可读，2~6 帧文案按位图主题推断，已登记交付表。
 *   实训 8-5 卡B：只用 bp.pick 调数值——页边距 16/24/32、Banner displayCount 1/2/2 +
 *   itemSpace 0/16/16 + 高度 160/140/214（sm 保持 8-4 的 160 与顶部 8，守住"手机不变"红线）、
 *   推荐 List.lanes 1/2/3（列间距 16、行间距 12/12/16）。数据与导航逻辑零改动。
 */
import { SessionManager, SessionUser, PaperSummaryCard, Typography,
  BreakpointState, BreakpointSystem } from '@zhititong/common'
import { RecommendedPaperItem } from '../model/BannerModel'
import { HomeViewModel } from '../viewModel/HomeViewModel'

/** Banner 叠加文字（纯展示文案，随位图主题走） */
interface BannerText {
  eyebrow: string
  title: string
  sub: string
}

// ===== 首页主组件（导出给外部使用） =====
@ComponentV2
export struct HomePage {
  // 三级导航：Home 域自持子栈（本章 Home 域详情走根栈，子栈预留）
  @Provider('homeStack') homeStack: NavPathStack = new NavPathStack()

  // 沉浸式详情：跨层级直取根栈（EXAM_DETAIL 注册在 AppNavigation.RootRouter，
  // homeStack 的域内路由表为空，push 详情页会白屏——与考卷列表页一致）
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 页面所有状态都在 ViewModel 上（@Local 持有实例）
  @Local viewModel: HomeViewModel = new HomeViewModel()

  // 断点（只读，8-5 卡B：只用 bp.pick 调数值，不改结构）
  @Local bp: BreakpointState = BreakpointSystem.getState()

  // 问候行用的用户名：直读运行态会话（与 MinePage 取的是同一个 SessionUser 实例）
  // 只做展示绑定，不判登录态、不触发任何请求——首页本来就是登录后才会进入的 Tab
  @Local sessionUser: SessionUser = SessionManager.getUser()

  // 6 帧 Banner：位图资源 + 叠加文案一一对应（顺序即设计稿 banner_01 ~ banner_06）
  private readonly bannerImages: Resource[] = [
    $r('app.media.banner_01_cert'), $r('app.media.banner_02_exam'),
    $r('app.media.banner_03_review'), $r('app.media.banner_04_ai'),
    $r('app.media.banner_05_certificate'), $r('app.media.banner_06_checkin')
  ]
  private readonly bannerTexts: BannerText[] = [
    { eyebrow: '模拟考试', title: 'HarmonyOS 认证', sub: '真题题型 · 限时作答' },
    { eyebrow: '开始考试', title: '全真模拟卷', sub: '限时答题 · 自动交卷' },
    { eyebrow: '逐题回顾', title: '错题解析', sub: '查漏补缺 · 稳步提分' },
    { eyebrow: 'AI 助教', title: '考点答疑', sub: '随问随答 · 即学即用' },
    { eyebrow: '我的证书', title: '通过即颁发', sub: '电子证书 · 长期有效' },
    { eyebrow: '每日签到', title: '坚持打卡', sub: '养成刷题好习惯' }
  ]

  /**
   * 问候语时段文案（纯展示格式化，P03 画板口径"下午好，student"）
   */
  private greeting(): string {
    const hour: number = new Date().getHours()
    if (hour < 12) {
      return '上午好'
    }
    if (hour < 18) {
      return '下午好'
    }
    return '晚上好'
  }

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
      Scroll() {
        Column({ space: 16 }) {
          // ===== 顶部问候：大标题 + 副标题（按 P03，无 hero 卡） =====
          Column({ space: 4 }) {
            Text(`${this.greeting()}，${this.sessionUser.username}`)
              .fontSize(Typography.DISPLAY)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .width('100%')
            Text('鸿蒙认证模拟考试')
              .fontSize(Typography.BODY_SMALL)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ top: this.bp.pick(8, 12, 16) })

          // ===== Banner 轮播：6 张设计稿位图 + 叠加文字，保留自动播放 =====
          Swiper() {
            ForEach(this.bannerImages, (image: Resource, index: number) => {
              Column() {
                // 叠加文字压在位图左侧（位图本身无字）
                Column({ space: 6 }) {
                  Text(this.bannerTexts[index].eyebrow)
                    .fontSize(Typography.CAPTION)
                    .fontColor($r('app.color.text_on_primary'))
                  Text(this.bannerTexts[index].title)
                    .fontSize(Typography.TITLE_1)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_on_primary'))
                  Text(this.bannerTexts[index].sub)
                    .fontSize(Typography.BODY_SMALL)
                    .fontColor($r('app.color.text_on_primary'))
                }
                .alignItems(HorizontalAlign.Start)
                .width('56%')
                .height('100%')
                .justifyContent(FlexAlign.Center)
                .padding({ left: 20 })
              }
              .width('100%')
              .height('100%')
              .backgroundImage(image)
              .backgroundImageSize(ImageSize.Cover)
            }, (image: Resource, index: number) => `banner_${index}`)
          }
          .autoPlay(true)
          .interval(3000)
          .indicator(true)
          // 8-5：md / lg 两张并排；sm 高度与间距保持 8-4（160 / 0），大屏按稿 140 / 214、itemSpace 16
          .displayCount(this.bp.pick(1, 2, 2))
          .itemSpace(this.bp.pick(0, 16, 16))
          .height(this.bp.pick(160, 140, 214))
          .borderRadius($r('app.float.radius_card'))
          .clip(true)

          // ===== 推荐试卷区 =====
          Text('推荐试卷')
            .fontSize(Typography.TITLE_1)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')

          // 每行一张独立白卡：直接用 PaperSummaryCard（原分组大卡容器按稿取消）
          // 8-5：lg/md 多列 lanes（1/2/3，列间距 16），行间距 sm/md 12、lg 16
          List({ space: this.bp.pick(12, 12, 16) }) {
            ForEach(this.viewModel.recommendPapers, (item: RecommendedPaperItem) => {
              ListItem() {
                PaperSummaryCard({
                  title: item.paper.paperName,
                  levelText: item.paper.levelName,
                  metaText: `${item.paper.questionCount} 题 · ${item.paper.duration} 分钟`,
                  bestScore: item.hasScore ? item.paper.bestScore : -1,
                  onTap: () => {
                    // 事件只转发：导航留在 View 层（原 PaperCard 的跳转逻辑移入本页）
                    // 沉浸式详情：push 到根栈，盖住底部 Tab（子栈路由表未注册该页面）
                    this.pageStack.pushPathByName(
                      this.viewModel.getExamDetailRoute(),
                      // 导航参数同样由 ViewModel 产出，View 不自行拼装业务参数
                      this.viewModel.getPaperRouteParam(item)
                    )
                  }
                })
              }
            }, (item: RecommendedPaperItem) => item.paper.id)
          }
          .width('100%')
          .lanes(this.bp.pick(1, 2, 3), 16)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
        }
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .width('100%')
        .padding({ left: this.bp.pick(16, 24, 32), right: this.bp.pick(16, 24, 32), bottom: 16 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.bg_page'))
    }
    .navDestination(this.HomeRouter)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}
