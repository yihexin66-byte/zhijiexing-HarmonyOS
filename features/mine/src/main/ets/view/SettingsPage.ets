import { RouteConstants, SessionManager, SessionUser, FontSetting, FONT_LEVELS, FontLevel,
  StudyPreferences, DAILY_GOAL_OPTIONS, DIRECTION_OPTIONS, StateKeys, TitleBar } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { cameraPicker, camera } from '@kit.CameraKit'
import { fileIo as fs } from '@kit.CoreFileKit'

@ComponentV2
export struct SettingsPage {
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()
  @Local pref: StudyPreferences = PersistenceV2.connect(StudyPreferences, StateKeys.STUDY_PREFERENCES, () => new StudyPreferences())!
  @Local font: FontSetting = PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting())!
  @Local sessionUser: SessionUser = SessionManager.getUser()
  @Local nickname: string = ''

  private navCtx: NavDestinationContext | undefined = undefined

  aboutToAppear(): void {
    this.nickname = this.sessionUser.displayName !== '' ? this.sessionUser.displayName : this.sessionUser.username
  }

  private displayName(): string {
    return this.sessionUser.displayName !== '' ? this.sessionUser.displayName : this.sessionUser.username
  }

  private avatarSource(): ResourceStr {
    return this.sessionUser.avatarPath !== '' ? this.sessionUser.avatarPath : $r('app.media.avatar_mascot')
  }

  private async saveAvatar(uri: string): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const dest: string = `${context.filesDir}/avatar_${Date.now()}.jpg`
      fs.copyFileSync(uri, dest)
      await SessionManager.updateAvatar(dest)
      this.getUIContext().getPromptAction().showToast({ message: '头像已更新' })
    } catch (e) {
      this.getUIContext().getPromptAction().showToast({ message: '头像保存失败，请重试' })
    }
  }

  private async chooseAvatar(): Promise<void> {
    try {
      const picker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker()
      const options: photoAccessHelper.PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions()
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE
      options.maxSelectNumber = 1
      const result: photoAccessHelper.PhotoSelectResult = await picker.select(options)
      if (result.photoUris.length > 0) {
        await this.saveAvatar(result.photoUris[0])
      }
    } catch (e) {
      this.getUIContext().getPromptAction().showToast({ message: '未选择图片' })
    }
  }

  private async takeAvatarPhoto(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const profile: cameraPicker.PickerProfile = new cameraPicker.PickerProfile()
      profile.cameraPosition = camera.CameraPosition.CAMERA_POSITION_BACK
      const result: cameraPicker.PickerResult =
        await cameraPicker.pick(context, [cameraPicker.PickerMediaType.PHOTO], profile)
      if (result.resultCode === 0 && result.resultUri !== '') {
        await this.saveAvatar(result.resultUri)
      }
    } catch (e) {
      this.getUIContext().getPromptAction().showToast({ message: '相机不可用，请改用相册' })
    }
  }

  private fontLevelLabel(): string {
    const index: number = FONT_LEVELS.findIndex((level: FontLevel) => level.size === this.font.fontSize)
    if (index >= 0) {
      return FONT_LEVELS[index].label
    }
    return '标准'
  }

  private async saveNickname(): Promise<void> {
    const name: string = this.nickname.trim()
    if (name === '') {
      this.getUIContext().getPromptAction().showToast({ message: '昵称不能为空' })
      return
    }
    await SessionManager.updateDisplayName(name)
    this.nickname = name
    this.getUIContext().getPromptAction().showToast({ message: '昵称已保存' })
  }

  private logout(): void {
    AlertDialog.show({
      title: '退出登录',
      message: '退出后仍保留本地学习数据。',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '退出',
        fontColor: $r('app.color.status_error'),
        action: () => {
          SessionManager.logout()
          this.pageStack.clear()
        }
      }
    })
  }

  @Builder
  sectionTitle(title: string) {
    Text(title)
      .fontSize(12)
      .fontColor($r('app.color.text_tertiary'))
      .width('100%')
      .padding({ left: 4, bottom: 8 })
      .textAlign(TextAlign.Start)
  }

  @Builder
  accountCard() {
    Column({ space: 14 }) {
      Row({ space: 12 }) {
        Image(this.avatarSource())
          .width(44)
          .height(44)
          .borderRadius(22)
          .objectFit(ImageFit.Cover)
          .border({ width: 2, color: Color.White })
        Column({ space: 2 }) {
          Text(this.displayName())
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(`${this.sessionUser.role === 'ADMIN' ? '管理员账号' : '学习账号'} · ${this.sessionUser.username}`)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        Text('已登录')
          .fontSize(9)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(7)
          .backgroundColor($r('app.color.brand_primary_soft'))
      }
      .width('100%')

      Row({ space: 8 }) {
        Text('更换头像')
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
        Blank()
        Text('相册')
          .fontSize(11)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 12, right: 12, top: 7, bottom: 7 })
          .borderRadius(10)
          .backgroundColor($r('app.color.brand_primary_soft'))
          .onClick(() => {
            this.chooseAvatar()
          })
        Text('拍照')
          .fontSize(11)
          .fontColor($r('app.color.brand_primary_pressed'))
          .padding({ left: 12, right: 12, top: 7, bottom: 7 })
          .borderRadius(10)
          .backgroundColor($r('app.color.brand_primary_soft'))
          .onClick(() => {
            this.takeAvatarPhoto()
          })
      }
      .width('100%')

      Row({ space: 8 }) {
        TextInput({ text: this.nickname, placeholder: '输入昵称' })
          .layoutWeight(1)
          .height(42)
          .fontSize(13)
          .fontColor($r('app.color.text_primary'))
          .placeholderColor($r('app.color.text_tertiary'))
          .backgroundColor('#F4F7FC')
          .borderRadius(12)
          .maxLength(16)
          .onChange((value: string) => {
            this.nickname = value
          })
        Text('保存')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .padding({ left: 16, right: 16, top: 11, bottom: 11 })
          .borderRadius(11)
          .backgroundColor($r('app.color.brand_primary'))
          .onClick(() => {
            this.saveNickname()
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .borderRadius(18)
    .backgroundColor($r('app.color.bg_card'))
  }

  @Builder
  choiceChip(label: string, selected: boolean, action: () => void) {
    Text(label)
      .fontSize(11)
      .fontWeight(selected ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(selected ? Color.White : $r('app.color.text_secondary'))
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .borderRadius(12)
      .backgroundColor(selected ? $r('app.color.brand_primary_pressed') : '#F4F7FC')
      .onClick(action)
  }

  @Builder
  learningCard() {
    Column() {
      Row({ space: 12 }) {
        Column() {
          Image($r('app.media.ic_growth'))
            .width(19)
            .height(19)
            .fillColor('#3F6FE8')
        }
        .width(38)
        .height(38)
        .justifyContent(FlexAlign.Center)
        .borderRadius(12)
        .backgroundColor('#EAF1FF')
        Column({ space: 2 }) {
          Text('每日学习目标')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(`当前 ${this.pref.dailyGoal} 分钟 / 天`)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      Scroll() {
        Row({ space: 8 }) {
          ForEach(DAILY_GOAL_OPTIONS, (value: number) => {
            this.choiceChip(`${value} 分`, this.pref.dailyGoal === value, () => {
              this.pref.dailyGoal = value
            })
          }, (value: number) => `${value}`)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .margin({ top: 12 })

      Divider()
        .strokeWidth(1)
        .color('#CCE9EEF5')
        .margin({ top: 16, bottom: 14 })

      Row({ space: 12 }) {
        Column() {
          Image($r('app.media.ic_book'))
            .width(19)
            .height(19)
            .fillColor('#A78BFA')
        }
        .width(38)
        .height(38)
        .justifyContent(FlexAlign.Center)
        .borderRadius(12)
        .backgroundColor('#F1ECFF')
        Column({ space: 2 }) {
          Text('学习方向')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('影响首页与成长页推荐')
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      Scroll() {
        Row({ space: 8 }) {
          ForEach(DIRECTION_OPTIONS, (value: string) => {
            this.choiceChip(value, this.pref.direction === value, () => {
              this.pref.direction = value
            })
          }, (value: string) => value)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .margin({ top: 12 })

      Divider()
        .strokeWidth(1)
        .color('#CCE9EEF5')
        .margin({ top: 16, bottom: 14 })

      Row({ space: 12 }) {
        Column() {
          Image($r('app.media.ic_fontsize'))
            .width(19)
            .height(19)
            .fillColor('#3F6FE8')
        }
        .width(38)
        .height(38)
        .justifyContent(FlexAlign.Center)
        .borderRadius(12)
        .backgroundColor('#EAF1FF')
        Column({ space: 2 }) {
          Text('字号大小')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(`当前 ${this.fontLevelLabel()} 档 · 全应用生效`)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      Scroll() {
        Row({ space: 8 }) {
          ForEach(FONT_LEVELS, (level: FontLevel) => {
            this.choiceChip(level.label, this.font.fontSize === level.size, () => {
              this.font.fontSize = level.size
            })
          }, (level: FontLevel) => level.label)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .borderRadius(18)
    .backgroundColor($r('app.color.bg_card'))
  }

  @Builder
  accountActions() {
    Column() {
      Row({ space: 12 }) {
        Column() {
          Image($r('app.media.ic_logout'))
            .width(19)
            .height(19)
            .fillColor($r('app.color.status_error'))
        }
        .width(38)
        .height(38)
        .justifyContent(FlexAlign.Center)
        .borderRadius(12)
        .backgroundColor('#FFECEC')
        Text('退出登录')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.status_error'))
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .onClick(() => {
        this.logout()
      })
    }
    .width('100%')
    .borderRadius(18)
    .backgroundColor($r('app.color.bg_card'))
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar({
          title: '学习设置',
          showBack: true,
          onBack: () => {
            this.navCtx?.pathStack.pop()
          }
        })

        Scroll() {
          Column({ space: 16 }) {
            this.sectionTitle('账号资料')
            this.accountCard()
            this.sectionTitle('学习偏好')
            this.learningCard()
            this.sectionTitle('账号操作')
            this.accountActions()
            Text('智解星 v1.0.0')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 6, bottom: 20 })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 4 })
        }
        .width('100%')
        .layoutWeight(1)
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
export function SettingsPageBuilder() {
  SettingsPage()
}
