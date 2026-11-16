/**
 * 字号令牌（单位 fp），与设计稿 12 个文字样式一一对应。
 * 实际字号 = 令牌 + FontSetting.fontSize（字号五档偏移）。
 */
export class Typography {
  static readonly DISPLAY: number = 24        // 大标题
  static readonly TITLE_1: number = 20        // 标题/一级
  static readonly TITLE_2: number = 17        // 标题/二级
  static readonly BODY_STEM: number = 16      // 正文/题干
  static readonly BODY: number = 15           // 正文/常规、正文/强调
  static readonly BODY_SMALL: number = 14     // 正文/小
  static readonly CAPTION: number = 12        // 说明、说明/强调
  static readonly BADGE: number = 10          // 角标
  static readonly NUMBER_LARGE: number = 40   // 数字/大（成绩）
  static readonly NUMBER_MEDIUM: number = 22  // 数字/中（倒计时、统计）

  /** 叠加字号档位偏移 */
  static scaled(base: number, offset: number): number {
    return base + offset
  }
}