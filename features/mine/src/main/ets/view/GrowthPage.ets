import { RouteConstants, AttemptRecord, StudyDayPoint, StudyPreferences, StateKeys } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { GrowthViewModel } from '../viewModel/GrowthViewModel'

@ComponentV2
export struct GrowthPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()
  @Local viewModel: GrowthViewModel = new GrowthViewModel()
  @Local pref: StudyPreferences = PersistenceV2.connect(StudyPreferences, StateKeys.STUDY_PREFERENCES, () => new StudyPreferences())!

  aboutToAppear(): void {
    this.viewModel.dailyGoal = this.pref.dailyGoal
    this.viewModel.load()
  }

  @Monitor('pref.dailyGoal')
  onDailyGoalChanged(): void {
    this.viewModel.dailyGoal = this.pref.dailyGoal
  }

  private openRecords(): void {
    this.pageStack.pushPathByName(RouteConstants.ATTEMPT_RECORD, null)
  }

  private openReview(record: AttemptRecord): void {
    this.pageStack.pushPathByName(RouteConstants.REVIEW, record.id)
  }

  private openCertificates(): void {
    this.pageStack.pushPathByName(RouteConstants.CERTIFICATE, null)
  }

  @Builder
  statCard(dotColor: ResourceColor, softColor: ResourceColor, value: string, label: string) {
    Column() {
      Stack() {
        Column()
          .width(24)
          .height(24)
          .borderRadius(8)
          .backgroundColor(softColor)
        Circle()
          .width(7)
          .height(7)
          .fill(dotColor)
      }
      .width(24)
      .height(24)
      .margin({ bottom: 8 })

      Text(value)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
        .margin({ bottom: 2 })
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
    .padding({ top: 13, bottom: 13, left: 12, right: 12 })
    .borderRadius(16)
    .backgroundColor($r('app.color.bg_card'))
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  sectionTitle(title: string, badge: string, action: string, onAction: () => void) {
    Row() {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      if (badge.length > 0) {
        Text(badge)
          .fontSize(10)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(6)
          .backgroundColor($r('app.color.brand_primary_soft'))
          .margin({ left: 8 })
      }
      Blank()
      if (action.length > 0) {
        Text(action)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .padding(4)
          .onClick(onAction)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  weeklyChart() {
    Column() {
      Row() {
        Text('学习时长')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))
        Blank()
        Image($r('app.media.ic_fire'))
          .width(14)
          .height(14)
          .fillColor($r('app.color.accent_orange'))
        Text(`每日目标 ${this.viewModel.dailyGoal} 分钟`)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ left: 3 })
      }
      .width('100%')

      Row({ space: 8 }) {
        ForEach(this.viewModel.days, (day: StudyDayPoint) => {
          Column({ space: 4 }) {
            Text(day.minutes > 0 ? `${day.minutes}` : ' ')
              .fontSize(9)
              .fontColor(day.isToday ? $r('app.color.brand_primary_pressed') : $r('app.color.text_tertiary'))
              .height(12)
            Column()
              .width('100%')
              .height(this.viewModel.barHeight(day.minutes))
              .borderRadius(7)
              .backgroundColor(day.isToday ? $r('app.color.brand_primary') :
                (day.minutes > 0 ? '#DCE7FF' : '#EDF2FB'))
            Text(day.label)
              .fontSize(9)
              .fontColor(day.isToday ? $r('app.color.brand_primary_pressed') : $r('app.color.text_tertiary'))
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .justifyContent(FlexAlign.End)
        }, (day: StudyDayPoint) => day.key)
      }
      .width('100%')
      .height(132)
      .alignItems(VerticalAlign.Bottom)
      .margin({ top: 14 })
    }
    .width('100%')
    .padding(18)
    .borderRadius(20)
    .backgroundColor($r('app.color.bg_card'))
    .border({ width: 1, color: '#66E9EEF5' })
    .shadow({ radius: 10, color: '#0A274C8A', offsetY: 2 })
  }

  @Builder
  performanceRing() {
    Stack() {
      Circle()
        .width(78)
        .height(78)
        .fill(Color.Transparent)
        .stroke('#EAF0FC')
        .strokeWidth(9)
      Progress({
        value: Math.round(this.viewModel.averageProgress() * 100),
        total: 100,
        type: ProgressType.Ring
      })
        .width(78)
        .height(78)
        .color($r('app.color.brand_primary'))
        .style({ strokeWidth: 9 })
      Column({ space: 1 }) {
        Text(this.viewModel.records.length > 0 ? `${this.viewModel.averageScore}` : '--')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('平均分')
          .fontSize(9)
          .fontColor($r('app.color.text_tertiary'))
      }
    }
    .width(96)
    .height(96)
  }

  @Builder
  performanceValue(value: string, label: string, color: ResourceColor) {
    Column({ space: 3 }) {
      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .maxLines(1)
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
        .maxLines(1)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  performanceCard() {
    Column() {
      Row({ space: 18 }) {
        this.performanceRing()
        this.performanceValue(`${this.viewModel.records.length}`, '已完成/套',
          $r('app.color.text_primary'))
        this.performanceValue(`${this.viewModel.passedCount}`, '通过/套',
          $r('app.color.accent_green_deep'))
        this.performanceValue(this.viewModel.records.length > 0 ? `${this.viewModel.highestScore}` : '--', '最高分',
          $r('app.color.brand_primary_pressed'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Divider()
        .strokeWidth(1)
        .color('#CCE9EEF5')
        .margin({ top: 10, bottom: 9 })

      Text(this.viewModel.suggestion())
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(16)
        .width('100%')

      if (this.viewModel.bestPaper.length > 0) {
        Row({ space: 7 }) {
          Image($r('app.media.ic_award'))
            .width(16)
            .height(16)
            .fillColor($r('app.color.accent_orange'))
          Text(`最高分试卷：${this.viewModel.bestPaper}`)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 9, bottom: 9 })
        .borderRadius(12)
        .backgroundColor('#FFFAF0')
        .margin({ top: 13 })
      }
    }
    .width('100%')
    .padding(18)
    .borderRadius(20)
    .backgroundColor($r('app.color.bg_card'))
    .border({ width: 1, color: '#66E9EEF5' })
    .shadow({ radius: 10, color: '#0A274C8A', offsetY: 2 })
  }

  @Builder
  recordRow(record: AttemptRecord) {
    Row({ space: 12 }) {
      Column() {
        Text(`${record.score}`)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(record.passed ? $r('app.color.accent_green_deep') : $r('app.color.accent_orange'))
      }
      .width(42)
      .height(42)
      .justifyContent(FlexAlign.Center)
      .borderRadius(13)
      .backgroundColor(record.passed ? '#E9F8E3' : '#FFF4E8')

      Column({ space: 3 }) {
        Text(record.paperName)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${record.startTime} · ${this.viewModel.usedTimeText(record.usedTime)}`)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 3 }) {
        Text(record.passed ? '已通过' : '未通过')
          .fontSize(10)
          .fontColor(record.passed ? $r('app.color.accent_green_deep') : $r('app.color.text_tertiary'))
        Text(this.viewModel.submitTypeText(record.submitType))
          .fontSize(9)
          .fontColor($r('app.color.text_tertiary'))
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({ left: 15, right: 15, top: 14, bottom: 14 })
    .borderRadius(16)
    .backgroundColor($r('app.color.bg_card'))
    .onClick(() => {
      this.openReview(record)
    })
  }

  @Builder
  recentArea() {
    if (this.viewModel.loading && this.viewModel.records.length === 0) {
      Row() {
        Text('正在同步考试记录…')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .height(72)
      .justifyContent(FlexAlign.Center)
      .borderRadius(18)
      .backgroundColor($r('app.color.bg_card'))
    } else if (this.viewModel.errorMessage !== '' && this.viewModel.records.length === 0) {
      Row() {
        Text(this.viewModel.errorMessage)
          .fontSize(11)
          .fontColor($r('app.color.status_error'))
          .layoutWeight(1)
          .maxLines(2)
        Text('重试')
          .fontSize(12)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .onClick(() => {
            this.viewModel.load()
          })
      }
      .width('100%')
      .padding(18)
      .borderRadius(18)
      .backgroundColor($r('app.color.bg_card'))
    } else if (this.viewModel.recentRecords.length === 0) {
      Row({ space: 12 }) {
        Column() {
          Image($r('app.media.ic_growth'))
            .width(21)
            .height(21)
            .fillColor($r('app.color.brand_primary'))
        }
        .width(42)
        .height(42)
        .justifyContent(FlexAlign.Center)
        .borderRadius(15)
        .backgroundColor($r('app.color.brand_primary_soft'))
        Column({ space: 3 }) {
          Text('还没有考试记录')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('去题库完成一套练习，记录会自动同步')
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(18)
      .borderRadius(18)
      .backgroundColor($r('app.color.bg_card'))
    } else {
      Column({ space: 9 }) {
        ForEach(this.viewModel.recentRecords, (record: AttemptRecord) => {
          this.recordRow(record)
        }, (record: AttemptRecord) => record.id)
      }
      .width('100%')
    }
  }

  @Builder
  certificateEntry() {
    Row({ space: 12 }) {
      Column() {
        Image($r('app.media.ic_award'))
          .width(22)
          .height(22)
          .fillColor($r('app.color.accent_orange'))
      }
      .width(44)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .borderRadius(15)
      .backgroundColor($r('app.color.accent_orange_soft'))

      Column({ space: 3 }) {
        Text('学习证书')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(this.viewModel.certificateCount > 0
          ? `已获得 ${this.viewModel.certificateCount} 张证书`
          : '通过考试后自动生成，可随时查看')
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Image($r('app.media.ic_right'))
        .width(14)
        .height(14)
        .fillColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding(16)
    .borderRadius(20)
    .backgroundColor($r('app.color.bg_card'))
    .onClick(() => {
      this.openCertificates()
    })
  }

  build() {
    Scroll() {
      Column({ space: 20 }) {
        Column({ space: 2 }) {
          Text('成长')
            .fontSize(21)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('用数据看见每天的努力')
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 8, bottom: 2 })

        Row({ space: 10 }) {
          this.statCard($r('app.color.brand_primary_pressed'), $r('app.color.brand_primary_soft'),
            this.viewModel.formatMinutes(this.viewModel.weekMinutes), '本周学习')
          this.statCard($r('app.color.accent_purple'), $r('app.color.accent_purple_soft'),
            `${this.viewModel.formatHours(this.viewModel.totalMinutes)} 小时`, '累计学习')
          this.statCard($r('app.color.accent_orange'), $r('app.color.accent_orange_soft'),
            `${this.viewModel.streak} 天`, '连续打卡')
        }
        .width('100%')

        Column({ space: 10 }) {
          this.sectionTitle('学习趋势', '最近 7 天', '', () => {})
          this.weeklyChart()
        }
        .width('100%')

        Column({ space: 10 }) {
          this.sectionTitle('考试表现', '', '全部记录', () => {
            this.openRecords()
          })
          this.performanceCard()
        }
        .width('100%')

        Column({ space: 10 }) {
          this.sectionTitle('最近记录', '', this.viewModel.records.length > 3 ? '查看全部' : '', () => {
            this.openRecords()
          })
          this.recentArea()
        }
        .width('100%')

        this.certificateEntry()
        Blank().height(12)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 6, bottom: 24 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .linearGradient({
      angle: 180,
      colors: [['#F7FAFF', 0], ['#F5F7FA', 0.55], ['#F9FBFF', 1]]
    })
  }
}
