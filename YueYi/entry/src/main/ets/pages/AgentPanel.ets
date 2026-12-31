import { abilityAccessCtrl } from '@kit.AbilityKit';
import { AgentResult, AgentService } from '../service/AgentService';
import { SpeechRecognizerService } from '../service/SpeechRecognizerService';
import { LocalAsrService } from '../service/LocalAsrService';
import { SpeechService } from '../service/SpeechService';
import { Palette, cardBg, fs, inkColor, lineColor, subColor } from '../common/Theme';


interface AgentBubble {
  id: number;
  text: string;
  mine: boolean;
}

@Component
export struct AgentPanel {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('ttsEnabled') ttsEnabled: boolean = true;
  @StorageLink('backendToken') backendToken: string = '';
  @StorageLink('cantoneseMode') cantoneseMode: boolean = true;
  @State input: string = '';
  @State asking: boolean = false;
  private nextMessageId: number = 2;
  @State messages: AgentBubble[] = [
    { id: 1, text: '您好，我是小粤。点左下角“语音”，按住说话；也可以直接打字。', mine: false }
  ];
  @State listening: boolean = false;
  @State speechBusy: boolean = false;
  private speechAttempt: number = 0;
  private held: boolean = false;
  private usingCloudAsr: boolean = false;
  private closed: boolean = false;
  @State speechHint: string = '';
  @State inputMode: number = 1;
  onClose: () => void = () => {};

  onAction: (result: AgentResult) => void = (result: AgentResult) => {};

  private chips: string[] = ['看广绣', '去最近的工坊', '新增工坊', '读给我听', '打开地图', '把字调大'];

  aboutToDisappear(): void {
    this.closed = true;
    this.cancelSpeech();
  }

  private async startSpeech(): Promise<void> {
    if (this.speechBusy || this.asking) {
      return;
    }
    this.held = true;
    this.speechBusy = true;
    const attempt = ++this.speechAttempt;
    this.speechHint = '正在准备麦克风…';
    try {
      const result = await abilityAccessCtrl.createAtManager().requestPermissionsFromUser(
        getContext(this), ['ohos.permission.MICROPHONE']);
      if (this.closed || attempt !== this.speechAttempt) {
        return;
      }
      if (result.authResults.length === 0 || result.authResults[0] !== 0) {
        this.speechBusy = false;
        this.speechHint = '请在系统设置中允许粤遗使用麦克风';
        return;
      }
    } catch (err) {
      if (!this.closed && attempt === this.speechAttempt) {
        this.speechBusy = false;
        this.speechHint = '无法申请麦克风权限，请改用文字输入';
      }
      return;
    }
    if (!this.held) {
      this.speechBusy = false;
      this.speechHint = '请重新按住说话';
      return;
    }

    // TTS and ASR must not hold the audio device at the same time.
    // The first reply is often still speaking when the user starts round two.
    SpeechService.stop();
    await new Promise<void>((resolve: () => void) => setTimeout(resolve, 180));
    // Cantonese recognition uses the local ASR service; /asr/pcm does not require login
    this.usingCloudAsr = this.cantoneseMode;
    if (this.usingCloudAsr) {
      try {
        await LocalAsrService.start(this.backendToken,
        (text: string) => {
          if (!this.closed && attempt === this.speechAttempt) {
            this.speechHint = '';
            this.send(text);
          }
        },
        (listening: boolean) => {
          if (!this.closed && attempt === this.speechAttempt) {
            this.listening = listening;
            this.speechHint = listening ? '正在录音（粤语），松开转写' : '正在转写粤语…';
          }
        },
        (message: string) => {
          if (!this.closed && attempt === this.speechAttempt) {
            this.listening = false;
            this.speechBusy = false;
            this.speechHint = message;
          }
        },
        () => {
          if (!this.closed && attempt === this.speechAttempt) {
            this.listening = false;
            this.speechBusy = false;
          }
        });
      } catch (err) {
        this.listening = false;
        this.speechBusy = false;
        this.speechHint = '粤语录音启动失败，请重试或改用文字输入';
      }
      return;
    }
    try {
      await SpeechRecognizerService.start(
      (text: string) => {
        if (!this.closed && attempt === this.speechAttempt) {
          this.speechHint = '';
          this.sendVoice(text);
        }
      },
      (listening: boolean) => {
        if (!this.closed && attempt === this.speechAttempt) {
          this.listening = listening;
          if (listening) {
            this.speechHint = '正在录音，松开识别';
          } else {
            this.speechHint = this.held ? '正在识别…' : this.speechHint;
          }
        }
      },
      (message: string) => {
        if (!this.closed && attempt === this.speechAttempt) {
          this.listening = false;
          this.speechBusy = false;
          this.speechHint = message;
        }
      },
      () => {
        if (!this.closed && attempt === this.speechAttempt) {
          this.listening = false;
          this.speechBusy = false;
          if (this.speechHint === '正在识别…') {
            this.speechHint = '';
          }
        }
      }
    );
    } catch (err) {
      this.listening = false;
      this.speechBusy = false;
      this.speechHint = '麦克风启动失败，请重试或改用文字输入';
    }
  }

  private stopSpeech(): void {
    this.held = false;
    if (this.listening) {
      this.speechHint = '正在识别…';
    } else if (this.speechBusy && this.speechHint === '正在准备麦克风…') {
      this.speechHint = '请重新按住说话';
    }
    if (this.usingCloudAsr) {
      LocalAsrService.stop();
    } else {
      SpeechRecognizerService.stop();
    }
  }

  private cancelSpeech(): void {
    this.speechAttempt++;
    this.held = false;
    this.listening = false;
    this.speechBusy = false;
    this.speechHint = '';
    if (this.usingCloudAsr) {
      LocalAsrService.cancel();
    } else {
      SpeechRecognizerService.cancel();
    }
  }

  /** Voice and text share one path: safety checks run locally, intent goes to the model. */
  private async sendVoice(text: string): Promise<void> {
    await this.route(text);
  }

  private async send(text: string): Promise<void> {
    await this.route(text);
  }

  private async route(text: string): Promise<void> {
    const value = text.trim();
    if (value.length === 0 || this.asking) {
      return;
    }
    const result = AgentService.handle(value);
    this.messages = [...this.messages, { id: this.nextMessageId++, text: value, mine: true }];
    this.input = '';
    if (value.length > 500) {
      this.showReply('问题请控制在 500 字以内。');
      return;
    }
    // Safety: log-in, payment and external-app requests are blocked locally
    if (result.risk === 'forbidden') {
      this.showReply(result.reply);
      return;
    }

    const token = this.backendToken;
    if (token.length === 0) {
      this.showReply('请先登录，我才能理解您的意思。');
      return;
    }
    this.asking = true;
    try {
      const intent = await AgentService.intent(value, token);
      if (this.closed || token !== this.backendToken) {
        return;
      }
      if (intent.action !== undefined && intent.action.length > 0 && intent.action !== 'none') {
        this.showReply(intent.reply);
        this.onAction({
          reply: intent.reply, action: intent.action, payload: '', risk: 'navigate'
        });
        return;
      }
      if (result.action === 'openLogin') {
        this.showReply(result.reply);
        this.onAction(result);
        return;
      }
      if (AgentService.isQuestion(value)) {
        const reply = await AgentService.ask(value, token);
        if (!this.closed && token === this.backendToken) {
          this.showReply(reply);
        }
        return;
      }
      this.showReply(intent.reply !== undefined && intent.reply.length > 0
        ? intent.reply : '我没听清，可以换个说法。');
    } catch (err) {
      if (!this.closed && token === this.backendToken) {
        this.showReply('我暂时连不上云端，稍后再试，或者直接用底部标签进入。');
      }
    } finally {
      this.asking = false;
    }
  }

  private showReply(reply: string): void {
    this.messages = [...this.messages, { id: this.nextMessageId++, text: reply, mine: false }];
    if (this.ttsEnabled) {
      SpeechService.speak(reply, this.cantoneseMode ? 'yue-Hans' : 'zh-CN');
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%').height('100%')
        .backgroundColor('#66000000')
        .onClick(() => this.onClose())

      Column() {
        Row() {
          Image($rawfile('images/xiaoyue.png')).width(42).height(42)
          Column({ space: 2 }) {
            Text('小粤')
              .fontSize(fs(17, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
            Text(this.asking ? '正在回答…' : '非遗问答与应用助手')
              .fontSize(fs(9, this.fontScale))
              .fontColor(Palette.green)
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 8 })
          Blank()
          Text(this.cantoneseMode ? '粤语' : '普通话')
            .fontSize(fs(9, this.fontScale))
            .fontColor(this.cantoneseMode ? '#FFFDF8' : Palette.cinnabar)
            .backgroundColor(this.cantoneseMode ? Palette.cinnabar : '#14B5462F')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(10)
            .margin({ right: 4 })
            .onClick(() => {
              this.cantoneseMode = !this.cantoneseMode;
              AppStorage.setOrCreate('cantoneseMode', this.cantoneseMode);
            })
          Text('×')
            .fontSize(23)
            .fontColor(subColor(this.darkMode))
            .padding(8)
            .onClick(() => this.onClose())
        }
        .width('100%')
        .padding({ left: 16, right: 12, top: 10, bottom: 8 })

        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.messages, (item: AgentBubble) => {
              Row() {
                Text(item.text)
                  .fontSize(fs(13, this.fontScale))
                  .lineHeight(fs(21, this.fontScale))
                  .fontColor(item.mine ? '#FFFDF8' : inkColor(this.darkMode))
                  .backgroundColor(item.mine ? Palette.cinnabar : (this.darkMode ? '#24302A' : '#F2EBDD'))
                  .borderRadius(14)
                  .padding(10)
                  .constraintSize({ maxWidth: '82%' })
              }
              .width('100%')
              .justifyContent(item.mine ? FlexAlign.End : FlexAlign.Start)
            }, (item: AgentBubble) => item.id.toString())
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 4, bottom: 8 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        Scroll() {
          Row({ space: 7 }) {
            ForEach(this.chips, (chip: string) => {
              Text(chip)
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
                .backgroundColor(this.darkMode ? '#2A3530' : '#F7EAE4')
                .borderRadius(13)
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .onClick(() => {
                  if (!this.listening) {
                    this.send(chip);
                  }
                })
            }, (chip: string) => chip)
          }
          .padding({ left: 14, right: 14, bottom: 8 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')

        Row({ space: 8 }) {
          Text(this.inputMode === 1 ? '语音' : '文字')
            .width(52).height(44)
            .textAlign(TextAlign.Center)
            .fontSize(fs(11, this.fontScale))
            .fontColor(this.inputMode === 1 ? Palette.cinnabar : '#FFFDF8')
            .backgroundColor(this.inputMode === 1
              ? (this.darkMode ? '#2A3530' : '#F7EAE4') : Palette.cinnabar)
            .borderRadius(22)
            .onClick(() => {
              this.cancelSpeech();
              this.inputMode = this.inputMode === 1 ? 0 : 1;
            })

          if (this.inputMode === 1) {
            TextInput({ placeholder: '输入文字，回车发送', text: this.input })
              .layoutWeight(1)
              .height(44)
              .fontSize(fs(13, this.fontScale))
              .fontColor(inkColor(this.darkMode))
              .placeholderColor(subColor(this.darkMode))
              .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
              .borderRadius(22)
              .onChange((value: string) => { this.input = value; })
              .onSubmit(() => this.send(this.input))
          } else {
            Text(this.listening ? '松开结束' : '按住说话')
              .layoutWeight(1)
              .height(48)
              .textAlign(TextAlign.Center)
              .fontSize(fs(14, this.fontScale))
              .fontColor('#FFFDF8')
              .backgroundColor(this.listening ? Palette.green : Palette.cinnabar)
              .borderRadius(24)
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  this.startSpeech();
                } else if (event.type === TouchType.Up) {
                  this.stopSpeech();
                } else if (event.type === TouchType.Cancel) {
                  this.cancelSpeech();
                }
              })
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 6, bottom: 8 })
        .border({ width: { top: 1 }, color: lineColor(this.darkMode) })

        if (this.speechHint.length > 0 || this.inputMode === 0) {
          Text(this.speechHint.length > 0 ? this.speechHint : '按住说话，松开识别')
            .fontSize(fs(10, this.fontScale))
            .fontColor(this.speechHint.length > 0 && !this.listening
              ? Palette.cinnabar : subColor(this.darkMode))
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ bottom: 10 })
        }
      }
      .width('100%')
      .height('68%')
      .backgroundColor(cardBg(this.darkMode))
      .borderRadius({ topLeft: 28, topRight: 28 })
      .border({ width: 1, color: lineColor(this.darkMode) })
      .shadow({ radius: 24, color: '#55000000', offsetY: -4 })
    }
    .width('100%').height('100%')
  }
}
