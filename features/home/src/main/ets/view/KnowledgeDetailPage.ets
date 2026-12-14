import { KnowledgePoint, KnowledgeSection, knowledgeById, KnowledgeProgress,
  StateKeys, TitleBar } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct KnowledgeDetailPage {
  @Local point: KnowledgePoint | undefined = undefined
  @Local progress: KnowledgeProgress = PersistenceV2.connect(KnowledgeProgress, StateKeys.KNOWLEDGE_PROGRESS, () => new KnowledgeProgress())!

  private navCtx: NavDestinationContext | undefined = undefined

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

  private load(id: string): void {
    this.point = knowledgeById(id)
    if (this.point !== undefined) {
      this.progress.markRead(this.point.id)
    }
  }

  @Builder
  sectionCard(section: KnowledgeSection) {
    Column({ space: 8 }) {
      Text(section.heading)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text(section.body)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(20)
        .width('100%')
      if (section.code !== undefined && section.code !== '') {
        Scroll() {
          Text(section.code)
            .fontSize(10)
            .fontColor('#DCE7FF')
            .fontFamily('monospace')
            .lineHeight(16)
            .padding(12)
            .width('100%')
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .borderRadius(12)
        .backgroundColor('#13243F')
      }
    }
    .width('100%')
    .padding(16)
    .borderRadius(18)
    .backgroundColor($r('app.color.bg_card'))
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '知识详情',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })

        if (this.point !== undefined) {
          Scroll() {
            Column({ space: 14 }) {
              Column({ space: 8 }) {
                Row({ space: 8 }) {
                  Text(this.point.tag)
                    .fontSize(10)
                    .fontColor(this.accent(this.point.tag))
                    .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                    .borderRadius(6)
                    .backgroundColor('#EAF1FF')
                  Text(`${this.point.minutes} 分钟`)
                    .fontSize(10)
                    .fontColor($r('app.color.text_tertiary'))
                }
                Text(this.point.title)
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .width('100%')
                Text(this.point.summary)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .lineHeight(20)
                  .width('100%')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              ForEach(this.point.sections, (section: KnowledgeSection) => {
                this.sectionCard(section)
              }, (section: KnowledgeSection) => section.heading)

              Column({ space: 6 }) {
                Text('内容来源')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
                Text(this.point.sourceTitle)
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.brand_primary_pressed'))
                Text(this.point.sourceUrl)
                  .fontSize(9)
                  .fontColor($r('app.color.text_tertiary'))
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .padding(14)
              .borderRadius(14)
              .backgroundColor('#F4F7FC')
              .alignItems(HorizontalAlign.Start)

              Blank().height(20)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 4 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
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
      const id: string = context.pathInfo.param as string
      this.load(id)
    })
  }
}

@Builder
export function KnowledgeDetailPageBuilder() {
  KnowledgeDetailPage()
}
