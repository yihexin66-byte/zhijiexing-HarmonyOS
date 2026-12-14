/** 列表卡片中的一套试卷：只含展示与跳转所需的字段 */
export class CardPaper {
  paperId: string = ''
  title: string = ''
  detail: string = ''
}

/** 推荐卡片的展示数据，字段名与卡片界面的 @Local 变量一一对应 */
export class RecommendCardData {
  title: string = '智解星 · 推荐试卷'
  detail: string = '正在加载推荐试卷'
  badge: string = '加载中'
  paperId: string = ''   // 实训 9-3 点击进入考试时使用
  papers: CardPaper[] = []   // 实训 9-4：列表卡片显示的多套试卷
  dimension: number = 0      // 实训 9-4：卡片尺寸，列表卡片据此选择背景与头部高度

  static loggedOut(): RecommendCardData {
    const data = new RecommendCardData()
    data.badge = '未登录'
    data.title = '登录后查看推荐试卷'
    data.detail = '打开智解星登录，再点击刷新'
    return data
  }

  static loggedIn(): RecommendCardData {
    const data = new RecommendCardData()
    data.badge = '已登录'
    data.title = '欢迎回到智解星'
    data.detail = '点击“换一套”加载推荐试卷'
    return data
  }
}
