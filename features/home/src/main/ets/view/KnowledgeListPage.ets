import { KNOWLEDGE_POINTS, KnowledgePoint, KnowledgeProgress, RouteConstants,
  StateKeys, TitleBar } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct KnowledgeListPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()
  @Local progress: KnowledgeProgress = PersistenceV2.connect(KnowledgeProgress, StateKeys.KNOWLEDGE_PROGRESS, () => new KnowledgeProgress())!

  private navCtx: NavDestinationContext | undefined = undefined

  private openDetail(id: string): void {
    this.pageStack.pushPathByName(RouteConstants.KNOWLEDGE_DETAIL, id)
  }

  private accent(tag: string): string {
    if (tag === '状态管理' || tag === '组件') {
      return '#A78BFA'
    }
    if (tag === 'ArkUI' || tag === '数据' || tag === '安全') {
      return '#3FAE6A'
    }
    if (tag === '网络' || tag === '性能' || tag === '通知') {
      return '#FFB347'
    }
    if (tag === '并发') {
      return '#F06767'
    }
    return '#3F6FE8'
  }

  private soft(tag: string): string {
    if (tag === '状态管理' || tag === '组件') {
      return '#F1ECFF'
    }
    if (tag === 'ArkUI' || tag === '数据' || tag === '安全') {
      return '#E9F8E3'
    }
    if (tag === '网络' || tag === '性能' || tag === '通知') {
      return '#FFF2DF'
    }
    if (tag === '并发') {
      return '#FFECEC'
    }
    return '#EAF1FF'
  }

  @Builder
  progressCard() {
    Column({ space: 10 }) {
      Row() {
        Text('学习进度')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))
        Blank()
        Text(`${this.progress.readIds.length}/${KNOWLEDGE_POINTS.length}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_primary_pressed'))
      }
      .width('100%')

      Row() {
        Row()
          .width(`${KNOWLEDGE_POINTS.length > 0 ? (this.progress.readIds.length / KNOWLEDGE_POINTS.length) * 100 : 0}%`)
          .height(7)
          .borderRadius(4)
          .backgroundColor($r('app.color.brand_primary'))
      }
      .width('100%')
      .height(7)
      .borderRadius(4)
      .backgroundColor('#EAF0FC')

      Text(`已学习 ${this.progress.readIds.length} 个知识点，配合题库效果更好`)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
        .width('100%')
    }
    .width('100%')
    .padding(16)
    .borderRadius(18)
    .backgroundColor($r('app.color.bg_card'))
  }

  @Builder
  knowledgeRow(point: KnowledgePoint) {
    Row({ space: 12 }) {
      Column() {
        Image($r('app.media.ic_book'))
          .width(20)
          .height(20)
          .fillColor(this.accent(point.tag))
      }
      .width(42)
      .height(42)
      .justifyContent(FlexAlign.Center)
      .borderRadius(14)
      .backgroundColor(this.soft(point.tag))

      Column({ space: 3 }) {
        Row({ space: 6 }) {
          Text(point.title)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          if (this.progress.isRead(point.id)) {
            Text('已读')
              .fontSize(8)
              .fontColor($r('app.color.accent_green_deep'))
              .padding({ left: 5, right: 5, top: 1, bottom: 1 })
              .borderRadius(5)
              .backgroundColor($r('app.color.accent_green_soft'))
          }
        }
        .width('100%')
        Text(point.summary)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(`${point.minutes} 分钟`)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
      Image($r('app.media.ic_right'))
        .width(16)
        .height(16)
        .fillColor('#B39AA7B8')
    }
    .width('100%')
    .padding(14)
    .borderRadius(16)
    .backgroundColor($r('app.color.bg_card'))
    .onClick(() => {
      this.openDetail(point.id)
    })
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '知识学习',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })

        List({ space: 10 }) {
          ListItem() {
            this.progressCard()
          }
          ForEach(KNOWLEDGE_POINTS, (point: KnowledgePoint) => {
            ListItem() {
              this.knowledgeRow(point)
            }
          }, (point: KnowledgePoint) => point.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 20, right: 20, bottom: 24 })
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .linearGradient({
        angle: 180,
        colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
      })
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navCtx = context
    })
  }
}

@Builder
export function KnowledgeListPageBuilder() {
  KnowledgeListPage()
}
