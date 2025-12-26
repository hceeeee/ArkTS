import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { DunhuangColors, RouterPaths } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { ResetPasswordRequest } from '../model/Models';

@Entry
@Component
struct ForgotPasswordPage {
  @State phone: string = '';
  @State code: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  @State countdown: number = 0;
  private timer: number = -1;

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  sendCode(): void {
    if (!this.phone.trim()) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }
    if (!/^1[3-9]\d{9}$/.test(this.phone)) {
      promptAction.showToast({ message: '请输入正确的手机号' });
      return;
    }

    this.countdown = 60;
    this.timer = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        clearInterval(this.timer);
        this.timer = -1;
      }
    }, 1000);

    promptAction.showToast({ message: '验证码已发送（测试验证码：123456）' });
  }

  async handleReset(): Promise<void> {
    if (!this.phone.trim()) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }
    if (!this.code.trim()) {
      promptAction.showToast({ message: '请输入验证码' });
      return;
    }
    if (!this.newPassword.trim()) {
      promptAction.showToast({ message: '请输入新密码' });
      return;
    }
    if (this.newPassword.length < 6 || this.newPassword.length > 16) {
      promptAction.showToast({ message: '密码长度需要6-16位' });
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码输入不一致' });
      return;
    }

    this.isLoading = true;
    try {
      const resetData: ResetPasswordRequest = {
        phone: this.phone,
        code: this.code,
        newPassword: this.newPassword
      };
      const response = await HttpUtil.post('/api/auth/reset-password', resetData);

      if (response.success) {
        promptAction.showToast({ message: '密码重置成功' });
        router.back();
      } else {
        promptAction.showToast({ message: response.message || '重置失败' });
      }
    } catch (error) {
      console.error('[Reset] Error:', JSON.stringify(error));
      promptAction.showToast({ message: '网络错误，请重试' });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor(DunhuangColors.TEXT_PRIMARY)
          .onClick(() => router.back())

        Text('找回密码')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(DunhuangColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Column().width(24)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })

      // 装饰
      Column() {
        Image($r('app.media.ic_dunhuang_pattern'))
          .width(100)
          .height(100)
          .opacity(0.15)
      }
      .width('100%')
      .height(120)
      .justifyContent(FlexAlign.Center)

      // 表单
      Column() {
        // 手机号
        Column() {
          Text('手机号')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入注册手机号', text: this.phone })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(InputType.PhoneNumber)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.phone = value;
            })
        }
        .width('100%')
        .margin({ bottom: 20 })

        // 验证码
        Column() {
          Text('验证码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          Row() {
            TextInput({ placeholder: '请输入验证码', text: this.code })
              .layoutWeight(1)
              .height(50)
              .fontSize(16)
              .backgroundColor(DunhuangColors.CARD_BG)
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
              .onChange((value: string) => {
                this.code = value;
              })

            Button(this.countdown > 0 ? `${this.countdown}s` : '获取验证码')
              .width(110)
              .height(50)
              .fontSize(14)
              .fontColor(this.countdown > 0 ? DunhuangColors.TEXT_LIGHT : DunhuangColors.WHITE)
              .backgroundColor(this.countdown > 0 ? DunhuangColors.DIVIDER : DunhuangColors.SECONDARY)
              .borderRadius(12)
              .margin({ left: 12 })
              .enabled(this.countdown === 0)
              .onClick(() => this.sendCode())
          }
        }
        .width('100%')
        .margin({ bottom: 20 })

        // 新密码
        Column() {
          Text('新密码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入新密码', text: this.newPassword })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(InputType.Password)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.newPassword = value;
            })
        }
        .width('100%')
        .margin({ bottom: 20 })

        // 确认密码
        Column() {
          Text('确认新密码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请再次输入新密码', text: this.confirmPassword })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(InputType.Password)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.confirmPassword = value;
            })
        }
        .width('100%')
        .margin({ bottom: 40 })

        // 重置按钮
        Button(this.isLoading ? '重置中...' : '重置密码')
          .width('100%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(DunhuangColors.WHITE)
          .backgroundColor(DunhuangColors.PRIMARY)
          .borderRadius(25)
          .enabled(!this.isLoading)
          .shadow({
            radius: 15,
            color: 'rgba(212,180,131,0.4)',
            offsetX: 0,
            offsetY: 8
          })
          .onClick(() => this.handleReset())
      }
      .width('100%')
      .padding({ left: 32, right: 32 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
