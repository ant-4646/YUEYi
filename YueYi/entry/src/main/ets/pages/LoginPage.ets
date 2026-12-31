import { UserProfile } from '../model/Models';
import { AppDatabase } from '../data/AppDatabase';
import { CreatorApiService } from '../service/CreatorApiService';
import { SessionStore } from '../service/SessionStore';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct LoginPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State step: number = 0;
  @State phone: string = '';
  @State code: string = '';
  @State password: string = '';
  @State loginMode: number = 0;
  @State nickname: string = '';
  @State avatarIndex: number = 0;
  @State countdown: number = 0;
  @State error: string = '';
  @State loading: boolean = false;
  private timer: number = -1;
  private closed: boolean = false;
  private avatars: string[] = [
    'images/avatars/a1.png', 'images/avatars/a2.png', 'images/avatars/a3.png'
  ];
  onClose: () => void = () => {};
  onSuccess: (user: UserProfile) => void = (user: UserProfile) => {};

  aboutToDisappear(): void {
    this.closed = true;
    if (this.timer >= 0) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  private toast(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message: message, duration: 2200 });
  }

  private sendCode(): void {
    if (!/^1[0-9]{10}$/.test(this.phone)) {
      this.error = '请输入 11 位手机号';
      return;
    }
    this.error = '';
    this.countdown = 60;
    this.toast('演示验证码：123456');
    if (this.timer >= 0) {
      clearInterval(this.timer);
    }
    this.timer = setInterval(() => {
      this.countdown -= 1;
      if (this.countdown <= 0) {
        this.countdown = 0;
        if (this.timer >= 0) {
          clearInterval(this.timer);
          this.timer = -1;
        }
      }
    }, 1000);
  }

  private async login(): Promise<void> {
    if (this.loading) {
      return;
    }
    if (!/^1[0-9]{10}$/.test(this.phone)) {
      this.error = '请输入 11 位手机号';
      return;
    }
    if (this.loginMode === 1) {
      if (this.password.length < 6) {
        this.error = '请输入至少 6 位密码';
        return;
      }
      if (this.password !== '123456') {
        this.error = '密码不正确，演示密码为 123456';
        return;
      }
      this.error = '';
      this.loading = true;
      try {
        let user = await AppDatabase.findUser(this.phone);
        if (user === null) {
          user = await AppDatabase.createUser(this.phone,
            '粤遗用户' + this.phone.slice(-4), this.avatars[0]);
        }
        await this.applyUser(user);
      } catch (err) {
        this.error = '登录失败，请稍后再试';
      }
      this.loading = false;
      return;
    }
    if (this.code.length !== 6) {
      this.error = '请输入 6 位验证码';
      return;
    }
    if (this.code !== '123456') {
      this.error = '验证码不正确，演示码为 123456';
      return;
    }
    this.error = '';
    this.loading = true;
    try {
      const user = await AppDatabase.findUser(this.phone);
      if (user === null) {
        this.step = 1;
        this.nickname = '粤遗新朋友';
        this.loading = false;
        return;
      }
      await this.applyUser(user);
    } catch (err) {
      this.error = '登录失败，请稍后再试';
    }
    this.loading = false;
  }

  private async register(): Promise<void> {
    if (this.loading) {
      return;
    }
    if (this.nickname.trim().length < 2) {
      this.error = '请填写至少 2 个字的昵称';
      return;
    }
    this.loading = true;
    try {
      const user = await AppDatabase.createUser(this.phone, this.nickname.trim(), this.avatars[this.avatarIndex]);
      await this.applyUser(user);
    } catch (err) {
      this.error = '创建用户失败，请稍后再试';
    }
    this.loading = false;
  }

  private async applyUser(user: UserProfile): Promise<void> {
    AppStorage.setOrCreate('backendToken', '');
    let token: string = '';
    try {
      token = await CreatorApiService.login(user.phone, '123456');
    } catch (err) {
      // Local demo features remain available without the backend.
    }
    if (this.closed) {
      return;
    }
    AppStorage.setOrCreate('backendToken', token);
    AppStorage.setOrCreate('isLoggedIn', true);
    AppStorage.setOrCreate('nickname', user.nickname);
    AppStorage.setOrCreate('avatar', user.avatar);
    AppStorage.setOrCreate('userId', user.id);
    AppStorage.setOrCreate('phone', user.phone);
    await SessionStore.save({
      loggedIn: true,
      token: token,
      nickname: user.nickname,
      avatar: user.avatar,
      userId: user.id,
      phone: user.phone
    });
    this.onSuccess(user);
  }

  @Builder
  hero() {
    Column({ space: 12 }) {
      Stack({ alignContent: Alignment.Center }) {
        Circle().width(90).height(90).fill(this.darkMode ? '#24302A' : '#F1E4D6')
        Image($rawfile('images/xiaoyue.png')).width(78).height(78)
      }
      Text(this.step === 0 ? '登录 / 注册' : '新建用户')
        .fontSize(fs(25, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
      Text(this.step === 0 ? '一个手机号，收藏您的岭南足迹' : '取一个您喜欢的名字，选一张头像')
        .fontSize(fs(11, this.fontScale))
        .fontColor(subColor(this.darkMode))
    }
    .width('100%')
    .padding({ top: 24, bottom: 18 })
  }

  @Builder
  inputBox(placeholder: string, value: string, type: InputType, onChange: (value: string) => void) {
    TextInput({ placeholder: placeholder, text: value })
      .width('100%')
      .height(50)
      .type(type)
      .fontSize(fs(15, this.fontScale))
      .fontColor(inkColor(this.darkMode))
      .placeholderColor(subColor(this.darkMode))
      .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
      .borderRadius(14)
      .padding({ left: 14, right: 14 })
      .onChange((text: string) => onChange(text))
  }

  @Builder
  loginStep() {
    Column({ space: 12 }) {
      Row({ space: 18 }) {
        Text('验证码登录')
          .fontSize(fs(12, this.fontScale))
          .fontWeight(this.loginMode === 0 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.loginMode === 0 ? Palette.cinnabar : subColor(this.darkMode))
          .border({ width: { bottom: this.loginMode === 0 ? 2 : 0 }, color: Palette.cinnabar })
          .padding({ bottom: 4 })
          .onClick(() => { this.loginMode = 0; this.error = ''; })
        Text('密码登录')
          .fontSize(fs(12, this.fontScale))
          .fontWeight(this.loginMode === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.loginMode === 1 ? Palette.cinnabar : subColor(this.darkMode))
          .border({ width: { bottom: this.loginMode === 1 ? 2 : 0 }, color: Palette.cinnabar })
          .padding({ bottom: 4 })
          .onClick(() => { this.loginMode = 1; this.error = ''; })
      }
      .width('100%')
      .margin({ bottom: 2 })

      this.inputBox(this.loginMode === 1 ? '请输入手机号 / 账号' : '请输入手机号',
        this.phone, InputType.PhoneNumber, (value: string) => {
        this.phone = value;
      })
      if (this.loginMode === 0) {
        Row({ space: 8 }) {
          TextInput({ placeholder: '请输入验证码', text: this.code })
            .layoutWeight(1)
            .height(50)
            .type(InputType.Number)
            .fontSize(fs(15, this.fontScale))
            .fontColor(inkColor(this.darkMode))
            .placeholderColor(subColor(this.darkMode))
            .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
            .borderRadius(14)
            .padding({ left: 14, right: 14 })
            .onChange((value: string) => { this.code = value; })
          Text(this.countdown > 0 ? this.countdown.toString() + 's' : '获取验证码')
            .fontSize(fs(11, this.fontScale))
            .fontColor(this.countdown > 0 ? subColor(this.darkMode) : Palette.cinnabar)
            .textAlign(TextAlign.Center)
            .width(96).height(50)
            .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
            .borderRadius(14)
            .onClick(() => {
              if (this.countdown === 0) {
                this.sendCode();
              }
            })
        }
        .width('100%')
      } else {
        this.inputBox('请输入密码', this.password, InputType.Password, (value: string) => {
          this.password = value;
        })
        Text('演示密码：123456')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
      }
      if (this.error.length > 0) {
        Text(this.error)
          .fontSize(fs(11, this.fontScale))
          .fontColor(Palette.cinnabar)
          .width('100%')
      }
      Text(this.loading ? '正在登录…' : '登录 / 注册')
        .fontSize(fs(15, this.fontScale))
        .fontColor('#FFFDF8')
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%').height(50)
        .backgroundColor(Palette.cinnabar)
        .borderRadius(25)
        .opacity(this.loading ? 0.7 : 1)
        .onClick(() => {
          if (!this.loading) {
            this.login();
          }
        })
      Text('未注册手机号将自动进入新建用户')
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
        .textAlign(TextAlign.Center)
      Text('登录即表示同意《用户协议》和《隐私政策》')
        .fontSize(fs(9, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
  }

  @Builder
  registerStep() {
    Column({ space: 12 }) {
      Text('手机号 ' + this.phone)
        .fontSize(fs(12, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Row({ space: 10 }) {
        ForEach(this.avatars, (item: string, index: number) => {
          Stack({ alignContent: Alignment.BottomEnd }) {
            Image($rawfile(item))
              .width(52).height(52)
              .borderRadius(26)
              .border({ width: this.avatarIndex === index ? 3 : 1, color: this.avatarIndex === index ? Palette.cinnabar : lineColor(this.darkMode) })
            if (this.avatarIndex === index) {
              Text('✓')
                .fontSize(9)
                .fontColor('#FFFDF8')
                .width(17).height(17)
                .borderRadius(9)
                .textAlign(TextAlign.Center)
                .backgroundColor(Palette.cinnabar)
            }
          }
          .onClick(() => { this.avatarIndex = index; })
        }, (item: string) => item)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      this.inputBox('取一个昵称', this.nickname, InputType.Normal, (value: string) => {
        this.nickname = value;
      })
      if (this.error.length > 0) {
        Text(this.error)
          .fontSize(fs(11, this.fontScale))
          .fontColor(Palette.cinnabar)
          .width('100%')
      }
      Text(this.loading ? '正在创建…' : '完成，进入粤遗')
        .fontSize(fs(15, this.fontScale))
        .fontColor('#FFFDF8')
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%').height(50)
        .backgroundColor(Palette.cinnabar)
        .borderRadius(25)
        .opacity(this.loading ? 0.7 : 1)
        .onClick(() => {
          if (!this.loading) {
            this.register();
          }
        })
      Text('‹ 返回登录')
        .fontSize(fs(11, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .onClick(() => {
          this.step = 0;
          this.error = '';
        })
    }
    .width('100%')
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Row() {
          Text('‹')
            .fontSize(30)
            .fontColor(inkColor(this.darkMode))
            .width(40)
            .onClick(() => this.onClose())
          Blank()
          Text('粤遗 · 账号')
            .fontSize(fs(10, this.fontScale))
            .fontColor(Palette.green)
        }
        .width('100%')
        .height(54)
        .padding({ left: 14, right: 16 })

        Scroll() {
          Column() {
            this.hero()
            Column() {
              if (this.step === 0) {
                this.loginStep()
              } else {
                this.registerStep()
              }
            }
            .width('100%')
            .padding(18)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(22)
            .border({ width: 1, color: lineColor(this.darkMode) })

            Text('小粤提示：您也可以直接语音输入手机号')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .margin({ top: 14, bottom: 24 })
          }
          .width('88%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%').height('100%')
      .backgroundColor(pageBg(this.darkMode))
    }
  }
}
