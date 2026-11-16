/**
 * 组件预览页（实训 8-3 步骤 5/6）
 * 仅开发期使用，不挂路由、不进业务流程。
 * 按「单选、多选、按钮、输入、答题、卡片、骨架」分组，每组一个 @Builder；
 * @Preview 不响应滚动与点击，因此超过一屏的分组拆成多个 @Preview，
 * 每个变体恰好一个演示。
 */
import {
  OptionCard, OptionState,
  ZtButton, ButtonKind, ZtInput, ZtTag, TagTone, ZtProgressBar,
  AnswerCardCell, CellState, CountdownBadge,
  PaperSummaryCard, PaperListRow, SubjectTile, RecordRow, CertificateCard,
  SettingRow, TitleBar, EmptyState, EmptyKind
} from '@zhititong/common'

// ---------- 分组标题 ----------
@Builder
function groupHeader(title: string) {
  Text(title).fontSize(17).fontWeight(FontWeight.Medium)
    .fontColor($r('app.color.text_primary'))
}

// ---------- 单选：OptionCard 五态（multiple=false，标号圆形） ----------
@Preview
@ComponentV2
struct SingleChoicePreview {
  build() {
    Column({ space: 12 }) {
      groupHeader('单选 · OptionCard 五态')
      OptionCard({ label: 'A', content: 'HarmonyOS 应用开发基础', state: OptionState.NORMAL })
      OptionCard({ label: 'B', content: 'ArkTS 语法精要', state: OptionState.SELECTED })
      OptionCard({ label: 'C', content: '一次开发多端部署', state: OptionState.CORRECT })
      OptionCard({ label: 'D', content: '分布式任务调度', state: OptionState.WRONG })
      OptionCard({ label: 'E', content: 'Stage 模型详解', state: OptionState.RIGHT })
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_page'))
  }
}

// ---------- 多选：OptionCard 五态（multiple=true，标号方角 6） ----------
@Preview
@ComponentV2
struct MultiChoicePreview {
  build() {
    Column({ space: 12 }) {
      groupHeader('多选 · OptionCard 五态')
      OptionCard({ label: 'A', content: '声明式 UI', multiple: true, state: OptionState.NORMAL })
      OptionCard({ label: 'B', content: '状态管理 V2', multiple: true, state: OptionState.SELECTED })
      OptionCard({ label: 'C', content: 'ArkUI 组件库', multiple: true, state: OptionState.CORRECT })
      OptionCard({ label: 'D', content: '自定义绘制', multiple: true, state: OptionState.WRONG })
      OptionCard({ label: 'E', content: '动画框架', multiple: true, state: OptionState.RIGHT })
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.bg_page'))
  }
}

// ---------- 按钮（协作卡 A）：4 类型 × 默认/禁用/加载中，超一屏拆三个 ----------
@Builder
function basics() {
  Column({ space: 12 }) {
    groupHeader('按钮 · 默认态（主要/次要/文字/危险）')
    ZtButton({ text: '主要按钮', kind: ButtonKind.PRIMARY })
    ZtButton({ text: '次要按钮', kind: ButtonKind.SECONDARY })
    ZtButton({ text: '文字按钮', kind: ButtonKind.TEXT })
    ZtButton({ text: '危险按钮', kind: ButtonKind.DANGER })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Builder
function basicsStates() {
  Column({ space: 12 }) {
    groupHeader('按钮 · 禁用/加载中')
    ZtButton({ text: '主要禁用', kind: ButtonKind.PRIMARY, disabled: true })
    ZtButton({ text: '次要禁用', kind: ButtonKind.SECONDARY, disabled: true })
    ZtButton({ text: '主要加载中', kind: ButtonKind.PRIMARY, loading: true })
    ZtButton({ text: '次要加载中', kind: ButtonKind.SECONDARY, loading: true })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Builder
function basicsTagProgress() {
  Column({ space: 12 }) {
    groupHeader('标签五色 / 进度条')
    Row({ space: 8 }) {
      ZtTag({ text: '基础', tone: TagTone.BLUE })
      ZtTag({ text: '通过', tone: TagTone.GREEN })
      ZtTag({ text: '存疑', tone: TagTone.ORANGE })
      ZtTag({ text: '未过', tone: TagTone.RED })
      ZtTag({ text: '未考', tone: TagTone.GRAY })
    }
    ZtProgressBar({ value: 0.6 })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Preview
@ComponentV2
struct BasicsPreview {
  build() {
    basics()
  }
}

@Preview
@ComponentV2
struct BasicsStatesPreview {
  build() {
    basicsStates()
  }
}

@Preview
@ComponentV2
struct BasicsTagProgressPreview {
  build() {
    basicsTagProgress()
  }
}

// ---------- 输入（协作卡 A）：默认/已输入/错误/禁用（聚焦态交互触发，预览含错误描边示意） ----------
@Builder
function inputs() {
  Column({ space: 12 }) {
    groupHeader('输入框 · 变体')
    ZtInput({ placeholder: '请输入账号' })
    ZtInput({ text: 'HarmonyOS', placeholder: '请输入账号' })
    ZtInput({ text: 'ab', placeholder: '请输入账号', errorText: '账号至少 3 个字符' })
    ZtInput({ text: '已禁用', placeholder: '请输入账号', disabled: true })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Preview
@ComponentV2
struct InputsPreview {
  build() {
    inputs()
  }
}

// ---------- 答题（协作卡 B）：答题卡格子六态 + 倒计时两态 ----------
@Builder
function answering() {
  Column({ space: 12 }) {
    groupHeader('答题卡格子 · 未答/已答/存疑/当前/答对/答错')
    Row({ space: 10 }) {
      AnswerCardCell({ index: 1, state: CellState.UNANSWERED })
      AnswerCardCell({ index: 2, state: CellState.ANSWERED })
      AnswerCardCell({ index: 3, state: CellState.FLAGGED })
      AnswerCardCell({ index: 4, state: CellState.CURRENT })
      AnswerCardCell({ index: 5, state: CellState.CORRECT })
      AnswerCardCell({ index: 6, state: CellState.WRONG })
    }
    groupHeader('倒计时 · 正常/紧急')
    Row({ space: 10 }) {
      CountdownBadge({ seconds: 2045 })
      CountdownBadge({ seconds: 180 })
    }
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Preview
@ComponentV2
struct AnsweringPreview {
  build() {
    answering()
  }
}

// ---------- 卡片（协作卡 C）：试卷卡/考卷行，超一屏拆两个 ----------
@Builder
function cards() {
  Column({ space: 12 }) {
    groupHeader('试卷卡 · 已考/未考')
    PaperSummaryCard({
      title: 'HarmonyOS 应用开发模拟卷', levelText: '基础',
      metaText: '35 题 · 60 分钟 · 及格 60', bestScore: 86
    })
    PaperSummaryCard({
      title: 'ArkTS 语法精要测验', levelText: '进阶',
      metaText: '20 题 · 30 分钟 · 及格 60', bestScore: -1
    })
    groupHeader('考卷行 · 带等级/不带等级')
    PaperListRow({
      title: '分布式任务调度单元测', levelText: '基础',
      questionCount: 25, durationMinutes: 45, passScore: 60,
      attemptText: '不限次数', bestScore: 72
    })
    PaperListRow({
      title: 'Stage 模型单元测',
      questionCount: 18, durationMinutes: 30, passScore: 60,
      attemptText: '3 次', bestScore: -1
    })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Builder
function cardsMore() {
  Column({ space: 12 }) {
    groupHeader('科目卡（图标居左）')
    SubjectTile({ name: 'HarmonyOS 基础', paperCount: 6, icon: $r('app.media.subject_01') })
    groupHeader('记录行 · 通过/未通过')
    RecordRow({
      title: 'HarmonyOS 应用开发模拟卷', timeText: '2026-11-02 14:20',
      submitTypeText: '手动交卷', score: 86, usedTimeText: '42 分 10 秒', passed: true
    })
    RecordRow({
      title: 'ArkTS 语法精要测验', timeText: '2026-11-05 09:10',
      submitTypeText: '超时自动交卷', score: 45, usedTimeText: '30 分 00 秒', passed: false
    })
    groupHeader('证书卡 · 有效/过期')
    CertificateCard({
      name: '张三', certNo: 'ZT-2026-000186',
      issueDate: '2026-10-01', expireDate: '2028-10-01', valid: true
    })
    CertificateCard({
      name: '张三', certNo: 'ZT-2024-000052',
      issueDate: '2024-06-01', expireDate: '2026-06-01', valid: false
    })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Preview
@ComponentV2
struct CardsPreview {
  build() {
    cards()
  }
}

@Preview
@ComponentV2
struct CardsMorePreview {
  build() {
    cardsMore()
  }
}

// ---------- 骨架（协作卡 D）：标题栏/设置行 + 空态六类（超一屏拆三个） ----------
@Builder
function skeleton() {
  Column({ space: 12 }) {
    groupHeader('标题栏 · 返回/大标题')
    TitleBar({ title: '考试记录' })
    TitleBar({ title: '我的', showBack: false })
    groupHeader('设置行 · 跳转/下拉值')
    SettingRow({ icon: $r('app.media.ic_history'), title: '考试记录' })
    SettingRow({ icon: $r('app.media.ic_fontsize'), title: '字号', value: '标准' })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Builder
function skeletonEmpty() {
  Column({ space: 12 }) {
    groupHeader('空态 · 无记录/无证书')
    EmptyState({ kind: EmptyKind.NO_RECORD })
    EmptyState({ kind: EmptyKind.NO_CERT })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Builder
function skeletonEmptyMore() {
  Column({ space: 12 }) {
    groupHeader('空态 · 无错题/无试卷')
    EmptyState({ kind: EmptyKind.NO_WRONG })
    EmptyState({ kind: EmptyKind.NO_PAPER })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Builder
function skeletonLoading() {
  Column({ space: 12 }) {
    groupHeader('空态 · 加载失败（含重试）/加载中')
    EmptyState({ kind: EmptyKind.LOAD_FAILED })
    EmptyState({ kind: EmptyKind.LOADING })
  }
  .width('100%')
  .padding(16)
  .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.bg_page'))
}

@Preview
@ComponentV2
struct SkeletonPreview {
  build() {
    skeleton()
  }
}

@Preview
@ComponentV2
struct SkeletonEmptyPreview {
  build() {
    skeletonEmpty()
  }
}

@Preview
@ComponentV2
struct SkeletonEmptyMorePreview {
  build() {
    skeletonEmptyMore()
  }
}

@Preview
@ComponentV2
struct SkeletonLoadingPreview {
  build() {
    skeletonLoading()
  }
}
