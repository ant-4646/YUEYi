import { Workshop } from '../model/Models';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';
import { TapGuard } from '../common/TapGuard';
import { WorkshopApiService } from '../service/WorkshopApiService';

/**
 * Contact workshop: bottom sheet.
 *
 * Privacy: the app never shows the owner's phone, WeChat or email. It shows a
 * masked number and the public online accounts only. The user enters their own
 * number, taps Request call, and the request is delivered to the workshop, which
 * calls back.
 * workshopId > 0 shows a single workshop; 0 lists every workshop (product and
 * cart pages use that form).
 */
@Component
export struct WorkshopContact {
  @Prop workshopId: number = 0;
  @Prop workshops: Workshop[] = [];
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('backendToken') backendToken: string = '';
  @StorageLink('phone') userPhone: string = '';
  @State callPhone: string = '';
  @State submitting: boolean = false;
  @State resultMsg: string = '';
  @State resultOk: boolean = false;
  onClose: () => void = () => {};

  aboutToAppear(): void {
    if (this.callPhone.length === 0) {
      this.callPhone = this.userPhone;
    }
  }

  private list(): Workshop[] {
    if (this.workshopId > 0) {
      return this.workshops.filter((item: Workshop) => item.id === this.workshopId);
    }
    return this.workshops;
  }

  private maskPhone(value: string): string {
    const text = value.trim();
    if (text.length < 8) {
      return text;
    }
    return text.substring(0, 3) + '****' + text.substring(text.length - 4);
  }

  private async requestCall(item: Workshop): Promise<void> {
    if (this.submitting) {
      return;
    }
    const phone = this.callPhone.trim();
    if (!/^1[0-9]{10}$/.test(phone)) {
      this.resultOk = false;
      this.resultMsg = '请填写 11 位手机号，方便工坊回电';
      TapGuard.speakOnly('请填写 11 位手机号，方便工坊回电');
      return;
    }
    this.submitting = true;
    this.resultMsg = '';
    try {
      await WorkshopApiService.requestCall(this.backendToken, item.id, phone, '');
      this.resultOk = true;
      this.resultMsg = '已提交回电请求，' + item.name + '会回电到 ' + this.maskPhone(phone);
      TapGuard.speakOnly(this.resultMsg);
      this.getUIContext().getPromptAction().showToast({ message: this.resultMsg, duration: 2400 });
    } catch (err) {
      this.resultOk = false;
      this.resultMsg = '提交失败，请检查网络后再试，或直接到工坊门店咨询';
      TapGuard.speakOnly(this.resultMsg);
    } finally {
      this.submitting = false;
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%').height('100%')
        .backgroundColor('#66000000')
        .onClick(() => this.onClose())

      Column({ space: 10 }) {
        Row() {
          Text(this.workshopId > 0 ? '联系工坊' : '联系工坊 · 选择工坊')
            .fontSize(fs(17, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Blank()
          Text('×')
            .fontSize(22)
            .fontColor(subColor(this.darkMode))
            .padding(8)
            .onClick(() => TapGuard.handle('关闭', () => this.onClose()))
        }
        .width('100%')

        Text('为保护工坊主隐私，这里不展示手机号；填写您的号码后点「请求拨打」，工坊会回电')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
          .lineHeight(fs(15, this.fontScale))

        Row({ space: 8 }) {
          Text('回电号码')
            .fontSize(fs(11, this.fontScale))
            .fontColor(inkColor(this.darkMode))
          TextInput({ placeholder: '请输入 11 位手机号', text: this.callPhone })
            .layoutWeight(1)
            .height(38)
            .fontSize(fs(15, this.fontScale))
            .fontColor(inkColor(this.darkMode))
            .placeholderColor(subColor(this.darkMode))
            .type(InputType.PhoneNumber)
            .backgroundColor(this.darkMode ? '#E8D9AE' : '#F2EBDF')
            .borderRadius(10)
            .padding({ left: 10, right: 10 })
            .onChange((value: string) => { this.callPhone = value; })
            .onClick(() => TapGuard.speakOnly('请输入 11 位手机号，方便工坊回电'))
            .onFocus(() => TapGuard.speakOnly('请输入 11 位手机号，方便工坊回电'))
        }
        .width('100%')

        if (this.resultMsg.length > 0) {
          Text(this.resultMsg)
            .fontSize(fs(10, this.fontScale))
            .fontColor(this.resultOk ? Palette.green : Palette.cinnabar)
            .width('100%')
            .lineHeight(fs(16, this.fontScale))
            .onClick(() => TapGuard.speakOnly(this.resultMsg))
        }

        Scroll() {
          Column({ space: 10 }) {
            ForEach(this.list(), (item: Workshop) => {
              Column({ space: 6 }) {
                Row() {
                  Text(item.name)
                    .fontSize(fs(14, this.fontScale))
                    .fontWeight(FontWeight.Bold)
                    .fontColor(inkColor(this.darkMode))
                    .layoutWeight(1)
                  Text(item.contactName.length > 0 ? item.contactName : '工坊主')
                    .fontSize(fs(11, this.fontScale))
                    .fontColor(subColor(this.darkMode))
                }
                .width('100%')
                .onClick(() => TapGuard.speakOnly(
                  item.name + '，' + (item.contactName.length > 0 ? item.contactName : '工坊主') +
                    '，电话 ' + item.phoneMasked + '，地址 ' + item.address))

                Text('电话：' + item.phoneMasked + '（脱敏显示）')
                  .fontSize(fs(12, this.fontScale))
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Palette.cinnabar)
                  .width('100%')
                  .onClick(() => TapGuard.speakOnly('电话脱敏显示，' + item.phoneMasked + '，请求拨打后由工坊回电'))

                Text(item.address)
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(subColor(this.darkMode))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')

                if (item.online.length > 0) {
                  Text('线上：' + item.online)
                    .fontSize(fs(10, this.fontScale))
                    .fontColor(Palette.green)
                    .width('100%')
                    .lineHeight(fs(16, this.fontScale))
                    .onClick(() => TapGuard.speakOnly('线上渠道，' + item.online))
                }

                Button(this.submitting ? '提交中…' : '请求拨打')
                  .fontSize(fs(12, this.fontScale))
                  .height(38)
                  .width('100%')
                  .fontColor('#FFFDF8')
                  .backgroundColor(Palette.cinnabar)
                  .enabled(!this.submitting)
                  .onClick(() => TapGuard.handle('请求拨打，' + item.name, () => { this.requestCall(item); }))
              }
              .width('100%')
              .padding(12)
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(14)
              .border({ width: 1, color: lineColor(this.darkMode) })
            }, (item: Workshop) => item.id.toString())
            if (this.list().length === 0) {
              Text('暂无工坊可联系')
                .fontSize(fs(12, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding(24)
            }
            Blank().height(16)
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('78%')
      .padding({ left: 20, right: 20, top: 16 })
      .backgroundColor(pageBg(this.darkMode))
      .borderRadius({ topLeft: 20, topRight: 20 })
    }
    .width('100%')
    .height('100%')
  }
}
