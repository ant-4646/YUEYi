import { AppDatabase } from '../data/AppDatabase';
import { CreatorApiService } from '../service/CreatorApiService';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct ProfilePage {
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('nickname') nickname: string = '未登录';
  @StorageLink('avatar') avatar: string = 'images/avatars/guest.png';
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('language') language: string = 'zh-CN';
  @StorageLink('notifyEnabled') notifyEnabled: boolean = true;
  @StorageLink('careMode') careMode: boolean = false;
  @StorageLink('ttsEnabled') ttsEnabled: boolean = true;
  @State showLanguage: boolean = false;
  @State showCare: boolean = false;
  @State careDraft: boolean = false;
  @State ttsDraft: boolean = true;
  @StorageLink('certificateReady') certificateReady: boolean = false;
  @StorageLink('certificateProgress') certificateProgress: number = 0;
  @StorageLink('creatorStatus') creatorStatus: string = 'none';
  @StorageLink('userId') profileUserId: number = 0;
  @StorageLink('phone') profilePhone: string = '';
  @StorageLink('isLoggedIn') profileLoggedIn: boolean = false;
  aboutToAppear(): void {
    this.loadCertificateStatus();
  }

  private async loadCertificateStatus(): Promise<void> {
    if (!this.profileLoggedIn || this.profileUserId <= 0) {
      this.certificateReady = false;
      this.certificateProgress = 0;
      return;
    }
    try {
      const status = await AppDatabase.getCertificateStatus(this.profileUserId);
      this.certificateReady = status.ready;
      this.certificateProgress = status.progress;
      try {
        this.creatorStatus = await CreatorApiService.getStatus(this.profilePhone);
      } catch (apiErr) {
        this.creatorStatus = await AppDatabase.getCreatorStatus(this.profileUserId);
      }
    } catch (err) {
      this.certificateReady = false;
      this.certificateProgress = 0;
    }
  }

  onLogin: () => void = () => {};
  onPersonalInfo: () => void = () => {};
  onFriends: () => void = () => {};
  onFriendRequests: () => void = () => {};
  onSettings: () => void = () => {};
  onArchive: () => void = () => {};
  onCertificate: () => void = () => {};
  onCreator: () => void = () => {};
  onWorkshopOwner: () => void = () => {};
  onTickets: () => void = () => {};
  onCart: () => void = () => {};
  onAmount: () => void = () => {};
  onLogistics: () => void = () => {};
  onSubmit: () => void = () => {};
  onReportWorkshop: () => void = () => {};
  onLogout: () => void = () => {};
  onOpenAgent: () => void = () => {};
  onLanguageChange: (language: string) => void = (language: string) => {};
  onNotifyChange: (enabled: boolean) => void = (enabled: boolean) => {};
  onCareApply: (care: boolean, tts: boolean) => void = (care: boolean, tts: boolean) => {};

  private t(zh: string, en: string): string {
    return this.language === 'en' ? en : zh;
  }

  private languageLabel(): string {
    if (this.language === 'en') {
      return 'English';
    }
    return '简体中文';
  }

  private toast(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message: message, duration: 1800 });
  }

  private openLanguage(): void {
    this.showLanguage = true;
    AppStorage.setOrCreate('hideTabBar', true);
  }

  private closeLanguage(): void {
    this.showLanguage = false;
    AppStorage.setOrCreate('hideTabBar', false);
  }

  private openCare(): void {
    this.careDraft = this.careMode;
    this.ttsDraft = this.ttsEnabled;
    this.showCare = true;
    AppStorage.setOrCreate('hideTabBar', true);
  }

  private closeCare(): void {
    this.showCare = false;
    AppStorage.setOrCreate('hideTabBar', false);
  }

  private applyCare(): void {
    this.careMode = this.careDraft;
    this.ttsEnabled = this.ttsDraft;
    this.onCareApply(this.careDraft, this.ttsDraft);
    this.closeCare();
  }

  private selectLanguage(value: string): void {
    this.language = value;
    this.onLanguageChange(value);
    this.closeLanguage();
  }

  aboutToDisappear(): void {
    if (this.showLanguage) {
      this.closeLanguage();
    }
    if (this.showCare) {
      this.closeCare();
    }
  }

  @Builder
  certificateRow() {
    Column({ space: 8 }) {
      Row({ space: 12 }) {
        Stack({ alignContent: Alignment.Center }) {
          Image($rawfile('images/icons/certificate.svg'))
            .width(24).height(24)
            .opacity(this.certificateReady ? 1 : 0.5)
        }
        .width(32).height(32)
        .backgroundColor(this.certificateReady ? Color.Transparent : '#D9D4CA')
        .borderRadius(8)

        Column({ space: 3 }) {
          Text('证书')
            .fontSize(fs(16, this.fontScale))
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F1F1F')
          Text(this.certificateReady ? '非遗学习纪念证书 · 已解锁' :
            '非遗学习纪念证书 · 完成学习后解锁')
            .fontSize(fs(11, this.fontScale))
            .fontColor('#474747')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.certificateReady ? '可查看' : '未解锁')
          .fontSize(fs(10, this.fontScale))
          .fontColor(this.certificateReady ? Palette.cinnabar : '#333333')
          .border({ width: 1, color: this.certificateReady ? Palette.cinnabar : '#8A8A8A' })
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(10)
      }
      .width('100%')

      if (!this.certificateReady) {
        Row() {
          Text('学习进度')
            .fontSize(fs(10, this.fontScale))
            .fontColor('#3A3A3A')
          Blank()
          Text(this.certificateProgress.toString() + '%')
            .fontSize(fs(11, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F1F1F')
        }
        .width('100%')
        Progress({ value: this.certificateProgress, total: 100, type: ProgressType.Linear })
          .width('100%')
          .height(8)
          .color(Palette.cinnabar)
          .backgroundColor('#D8D2C6')
        Text('完成课程学习并通过作业审核后，证书恢复彩色并可查看')
          .fontSize(fs(10, this.fontScale))
          .fontColor('#474747')
          .width('100%')
          .lineHeight(fs(17, this.fontScale))
      }
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .backgroundColor(this.certificateReady ? cardBg(this.darkMode) : '#F1EEE7')
    .border({ width: 1, color: this.certificateReady ? lineColor(this.darkMode) : '#CFC8BA' })
    .borderRadius(12)
    .onClick(() => {
      if (!this.profileLoggedIn) {
        this.onLogin();
      } else {
        this.onCertificate();
      }
    })
  }

  private creatorText(): string {
    if (this.creatorStatus === 'approved') {
      return '已开放';
    }
    if (this.creatorStatus === 'pending') {
      return '审核中';
    }
    if (this.creatorStatus === 'rejected') {
      return '未通过';
    }
    return '未开放';
  }

  @Builder
  row(icon: string, title: string, value: string, danger: boolean, onTap: () => void) {
    Row({ space: 12 }) {
      Image($rawfile(icon))
        .width(32).height(32)
        .padding(6)
        .objectFit(ImageFit.Contain)
        .backgroundColor(danger ? '#F5E8E2' : '#E5EDE6')
        .borderRadius(10)
      Text(title)
        .fontSize(fs(15, this.fontScale))
        .fontColor(danger ? Palette.cinnabar : inkColor(this.darkMode))
        .layoutWeight(1)
      Text(value)
        .fontSize(fs(11, this.fontScale))
        .fontColor(subColor(this.darkMode))
      Text('›')
        .fontSize(18)
        .fontColor(subColor(this.darkMode))
    }
    .width('100%')
    .height(60)
    .padding({ left: 16, right: 16 })
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
    .onClick(() => onTap())
  }

  @Builder
  notifyRow() {
    Row({ space: 12 }) {
      Image($rawfile('images/icons/bell_line.png'))
        .width(32).height(32)
        .padding(6)
        .objectFit(ImageFit.Contain)
        .backgroundColor('#E5EDE6')
        .borderRadius(10)
      Column({ space: 3 }) {
        Text(this.t('信息提醒', 'Notifications'))
          .fontSize(fs(15, this.fontScale))
          .fontColor(inkColor(this.darkMode))
        Text(this.t('活动、预约、群聊提醒', 'Events, bookings and chats'))
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: this.notifyEnabled })
        .selectedColor(Palette.green)
        .onChange((isOn: boolean) => {
          this.notifyEnabled = isOn;
          this.onNotifyChange(isOn);
          this.toast(isOn ? this.t('信息提醒已开启', 'Notifications on') :
            this.t('信息提醒已关闭', 'Notifications off'));
        })
    }
    .width('100%')
    .height(68)
    .padding({ left: 16, right: 16 })
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
  }

  @Builder
  careRow() {
    Row({ space: 12 }) {
      Image($rawfile('images/icons/care_line.png'))
        .width(32).height(32)
        .padding(6)
        .objectFit(ImageFit.Contain)
        .backgroundColor('#F5E8E2')
        .borderRadius(10)
      Column({ space: 3 }) {
        Text(this.t('关怀模式', 'Care mode'))
          .fontSize(fs(15, this.fontScale))
          .fontColor(inkColor(this.darkMode))
        Text(this.t('大字、语音播报、简化提示', 'Larger text, voice and simpler hints'))
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text(this.careMode ? this.t('已开启', 'On') : this.t('未开启', 'Off'))
        .fontSize(fs(10, this.fontScale))
        .fontColor(this.careMode ? Palette.cinnabar : subColor(this.darkMode))
      Text('›')
        .fontSize(18)
        .fontColor(subColor(this.darkMode))
    }
    .width('100%')
    .height(68)
    .padding({ left: 16, right: 16 })
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
    .onClick(() => this.openCare())
  }

  @Builder
  careSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%').height('100%')
        .backgroundColor('#66000000')
        .onClick(() => this.closeCare())

      Column({ space: 0 }) {
        Row() {
          Text(this.t('关怀模式', 'Care mode'))
            .fontSize(fs(18, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Blank()
          Text('×')
            .fontSize(23)
            .fontColor(subColor(this.darkMode))
            .padding(6)
            .onClick(() => this.closeCare())
        }
        .width('100%')
        .padding({ left: 18, right: 14, top: 14, bottom: 6 })

        Row({ space: 10 }) {
          Column({ space: 3 }) {
            Text(this.t('启用关怀模式', 'Enable care mode'))
              .fontSize(fs(15, this.fontScale))
              .fontColor(inkColor(this.darkMode))
            Text(this.t('字体放大，提示更简洁', 'Larger text and simpler hints'))
              .fontSize(fs(9, this.fontScale))
              .fontColor(subColor(this.darkMode))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.careDraft })
            .selectedColor(Palette.cinnabar)
            .onChange((isOn: boolean) => { this.careDraft = isOn; })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 14, bottom: 14 })
        .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })

        Row({ space: 10 }) {
          Column({ space: 3 }) {
            Text(this.t('开始语音播报', 'Start voice broadcast'))
              .fontSize(fs(15, this.fontScale))
              .fontColor(inkColor(this.darkMode))
            Text(this.t('朗读页面内容和操作提示', 'Read pages and action hints aloud'))
              .fontSize(fs(9, this.fontScale))
              .fontColor(subColor(this.darkMode))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.ttsDraft })
            .selectedColor(Palette.cinnabar)
            .onChange((isOn: boolean) => { this.ttsDraft = isOn; })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 14, bottom: 14 })
        .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })

        Text(this.t('保存设置', 'Save settings'))
          .fontSize(fs(14, this.fontScale))
          .fontColor('#FFFDF8')
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)
          .width('100%')
          .height(48)
          .backgroundColor(Palette.cinnabar)
          .borderRadius(0)
          .margin({ top: 16 })
          .onClick(() => this.applyCare())

        Text(this.t('设置会保存到您的账号', 'Saved to your account'))
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 10, bottom: 24 })
      }
      .width('100%')
      .backgroundColor(cardBg(this.darkMode))
      .borderRadius({ topLeft: 24, topRight: 24 })
      .border({ width: 1, color: lineColor(this.darkMode) })
    }
    .width('100%').height('100%')
  }

  @Builder
  languageSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%').height('100%')
        .backgroundColor('#66000000')
        .onClick(() => this.closeLanguage())

      Column({ space: 0 }) {
        Row() {
          Text(this.t('选择语言', 'Choose language'))
            .fontSize(fs(18, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Blank()
          Text('×')
            .fontSize(23)
            .fontColor(subColor(this.darkMode))
            .padding(6)
            .onClick(() => this.closeLanguage())
        }
        .width('100%')
        .padding({ left: 18, right: 14, top: 14, bottom: 8 })

        this.languageOption('简体中文', 'zh-CN')
        this.languageOption('English', 'en')
        Text(this.t('语言设置会保存到您的账号', 'Language is saved to your account'))
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
          .padding({ left: 18, right: 18, top: 10, bottom: 22 })
      }
      .width('100%')
      .backgroundColor(cardBg(this.darkMode))
      .borderRadius({ topLeft: 24, topRight: 24 })
      .border({ width: 1, color: lineColor(this.darkMode) })
    }
    .width('100%').height('100%')
  }

  @Builder
  languageOption(label: string, value: string) {
    Row({ space: 10 }) {
      Text(label)
        .fontSize(fs(15, this.fontScale))
        .fontColor(inkColor(this.darkMode))
        .layoutWeight(1)
      if (this.language === value) {
        Text('✓')
          .fontSize(15)
          .fontColor(Palette.cinnabar)
          .fontWeight(FontWeight.Bold)
      }
    }
    .width('100%')
    .height(52)
    .padding({ left: 18, right: 18 })
    .backgroundColor(this.language === value
      ? (this.darkMode ? '#2A3530' : '#F5E8E2')
      : Color.Transparent)
    .onClick(() => this.selectLanguage(value))
  }

  private async pickAvatar(): Promise<void> {
    try {
      const picker = new photoAccessHelper.PhotoViewPicker();
      const result = await picker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      if (result.photoUris.length === 0) {
        return;
      }
      const uri = result.photoUris[0];
      this.avatar = uri;
      AppStorage.setOrCreate('avatar', uri);
      const userId = AppStorage.get<number>('userId') ?? 0;
      await AppDatabase.updateUserAvatar(userId, uri);
      this.getUIContext().getPromptAction().showToast({
        message: '头像已更新', duration: 1600
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '选择头像失败，请检查相册权限', duration: 2000
      });
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Scroll() {
        Column() {
        Row() {
          Text(this.t('我的', 'Me'))
            .fontSize(fs(27, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Blank()
          Text(this.t('广东非遗 · 粤遗', 'Guangdong ICH · YueYi'))
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 16, bottom: 10 })

        Column({ space: 0 }) {
          Row({ space: 14 }) {
            Stack({ alignContent: Alignment.Center }) {
              Image(this.avatar.indexOf('images/') === 0 ? $rawfile(this.avatar) : this.avatar)
                .width(72).height(72)
                .borderRadius(36)
                .border({ width: 2, color: Palette.gold })

              if (!this.isLoggedIn) {
                Text('+')
                  .fontSize(20)
                  .fontColor('#FFFDF8')
                  .width(24).height(24)
                  .borderRadius(12)
                  .textAlign(TextAlign.Center)
                  .backgroundColor(Palette.cinnabar)
                  .position({ x: 52, y: 50 })
              }
            }
            Column({ space: 5 }) {
              Text(this.isLoggedIn ? this.nickname : this.t('登录 / 注册', 'Log in / Sign up'))
                .fontSize(fs(21, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Text(this.isLoggedIn
                ? this.t('欢迎回来，今天想看哪一项非遗？', 'Welcome back. What would you like to see today?')
                : this.t('登录后同步评论、打卡和群聊', 'Log in to sync comments, check-ins and chats'))
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('›')
              .fontSize(22)
              .fontColor(subColor(this.darkMode))
          }
          .width('100%')
          .padding(18)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(22)
          .border({ width: 1, color: lineColor(this.darkMode) })
          .onClick(() => {
            if (this.isLoggedIn) {
              this.onPersonalInfo();
            } else {
              this.onLogin();
            }
          })

          if (this.language === 'en') {
            Column() {
              this.row('images/icons/language_line.png', 'Language', 'English', false,
                () => this.openLanguage())
              this.notifyRow()
              this.careRow()
              this.row('images/icons/ticket_line.png', 'Tickets', 'Event entry codes', false,
                () => this.onTickets())
              this.row('images/icons/cart_line.png', 'Cart', 'Material packs', false,
                () => this.onCart())
              this.row('images/icons/wallet_line.png', 'Amount', 'Material pack balance', false,
                () => this.onAmount())
              this.row('images/icons/truck_line.png', 'Logistics', 'Shipping status', false,
                () => this.onLogistics())
              this.row('images/icons/book_line.png', 'Learning archive', 'Courses and chapters', false,
                () => this.onArchive())
              this.row('images/icons/certificate.svg', 'My certificates',
                this.certificateReady ? 'View certificates' : 'Learning ' + this.certificateProgress.toString() + '%',
                false, () => {
                  if (!this.profileLoggedIn) {
                    this.onLogin();
                  } else {
                    this.onCertificate();
                  }
                })
              this.row('images/icons/creator.svg', 'Creator center', this.creatorText(), false, () => {
                if (!this.profileLoggedIn) {
                  this.onLogin();
                } else {
                  this.onCreator();
                }
              })
              this.row('images/icons/tool_line.png', 'Workshop owner', 'Call-back requests', false,
          () => this.onWorkshopOwner())
        this.row('images/icons/add_line.png', 'Add heritage', 'Projects, workshops, events', false,
                () => this.onSubmit())
              this.row('images/icons/map_off.png', 'Report workshop', 'Add a workshop missing on the map', false,
                () => this.onReportWorkshop())
              this.row('images/icons/settings_line.png', 'Settings', 'Text · Dark · XiaoYue', false,
                () => this.onSettings())
              if (this.isLoggedIn) {
                this.row('images/icons/logout_line.png', 'Log out', '', true, () => this.onLogout())
              }
            }
            .width('100%')
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(18)
            .border({ width: 1, color: lineColor(this.darkMode) })
            .margin({ top: 14 })
          } else {
            Column() {
              this.row('images/icons/language_line.png', '语言', '简体中文', false,
                () => this.openLanguage())
              this.notifyRow()
              this.careRow()
              this.row('images/icons/user_on.png', '好友', '好友列表与私聊', false,
                () => this.onFriends())
              this.row('images/icons/bell_line.png', '新的朋友', '好友申请', false,
                () => this.onFriendRequests())
              this.row('images/icons/ticket_line.png', '门票', '活动入场码', false,
                () => this.onTickets())
              this.row('images/icons/cart_line.png', '购物车', '材料包', false,
                () => this.onCart())
              this.row('images/icons/wallet_line.png', '金额', '材料包费用', false,
                () => this.onAmount())
              this.row('images/icons/truck_line.png', '物流', '发货与快递', false,
                () => this.onLogistics())
              this.row('images/icons/book_line.png', '学习档案', '课程与章节', false,
                () => this.onArchive())
              this.row('images/icons/certificate.svg', '我的证书',
                this.certificateReady ? '查看证书' : '学习中 ' + this.certificateProgress.toString() + '%',
                false, () => {
                  if (!this.profileLoggedIn) {
                    this.onLogin();
                  } else {
                    this.onCertificate();
                  }
                })
              this.row('images/icons/creator.svg', '创作者中心', this.creatorText(), false, () => {
                if (!this.profileLoggedIn) {
                  this.onLogin();
                } else {
                  this.onCreator();
                }
              })
              this.row('images/icons/tool_line.png', '工坊主工作台', '查看回电请求', false,
          () => this.onWorkshopOwner())
        this.row('images/icons/add_line.png', '补充非遗', '项目、工坊、传承人、活动', false,
                () => this.onSubmit())
              this.row('images/icons/map_off.png', '上报工坊', '补充地图上没有的非遗工坊', false,
                () => this.onReportWorkshop())
              this.row('images/icons/settings_line.png', '设置', '字体 · 夜间 · 小粤', false,
                () => this.onSettings())
              if (this.isLoggedIn) {
                this.row('images/icons/logout_line.png', '退出登录', '', true, () => this.onLogout())
              }
            }
            .width('100%')
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(18)
            .border({ width: 1, color: lineColor(this.darkMode) })
            .margin({ top: 14 })
          }
        }
        .width('90%')

        Blank().height(120)
        }
        .width('100%')
        .backgroundColor(pageBg(this.darkMode))
      }
      .width('100%').height('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      if (this.showLanguage) {
        this.languageSheet()
      }
      if (this.showCare) {
        this.careSheet()
      }
    }
    .width('100%').height('100%')
  }
}
