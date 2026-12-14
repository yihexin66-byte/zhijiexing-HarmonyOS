import { OptionItem } from './QuestionModel'

/** 本地保存的题目快照：错题本和收藏共用 */
export interface SavedQuestion {
  questionId: string
  paperName: string
  type: string
  content: string
  options: OptionItem[]
  correctAnswer: string
  userAnswer: string
  analysis: string
  savedAt: number
}

@ObservedV2
export class SavedQuestionStore {
  @Trace wrongQuestions: SavedQuestion[] = []
  @Trace favorites: SavedQuestion[] = []

  isFavorite(questionId: string): boolean {
    return this.favorites.some((item: SavedQuestion) => item.questionId === questionId)
  }

  addFavorite(item: SavedQuestion): void {
    this.favorites = this.favorites.filter((q: SavedQuestion) => q.questionId !== item.questionId)
    this.favorites = [item, ...this.favorites]
  }

  removeFavorite(questionId: string): void {
    this.favorites = this.favorites.filter((q: SavedQuestion) => q.questionId !== questionId)
  }

  addWrong(item: SavedQuestion): void {
    this.wrongQuestions = this.wrongQuestions.filter((q: SavedQuestion) => q.questionId !== item.questionId)
    this.wrongQuestions = [item, ...this.wrongQuestions]
  }

  removeWrong(questionId: string): void {
    this.wrongQuestions = this.wrongQuestions.filter((q: SavedQuestion) => q.questionId !== questionId)
  }
}
