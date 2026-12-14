/** 知识学习阅读进度：只存已读 id，与知识点静态数据解耦 */
@ObservedV2
export class KnowledgeProgress {
  @Trace readIds: string[] = []

  isRead(id: string): boolean {
    return this.readIds.includes(id)
  }

  markRead(id: string): void {
    if (this.readIds.includes(id)) {
      return
    }
    const next: string[] = this.readIds.slice()
    next.push(id)
    this.readIds = next
  }
}
