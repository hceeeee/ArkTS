import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { DunhuangColors, StorageKeys, RouterPaths } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { RegisterRequest, LoginResponse } from '../model/Models';

@Entry
@Component
struct RegisterPage {
  @State username: string = '';
  @State phone: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  validateForm(): boolean {
    if (!this.username.trim()) {
      promptAction.showToast({ message: '请输入用户名' });
      return false;
    }
    if (!this.phone.trim()) {
      promptAction.showToast({ message: '请输入手机号' });
      return false;
    }
    if (!/^1[3-9]\d{9}$/.test(this.phone)) {
      promptAction.showToast({ message: '请输入正确的手机号' });
      return false;
    }
    if (!this.password.trim()) {
      promptAction.showToast({ message: '请输入密码' });
      return false;
    }
    if (this.password.length < 6 || this.password.length > 16) {
      promptAction.showToast({ message: '密码长度需要6-16位' });
      return false;
    }
    if (!/^(?=.*[a-zA-Z])(?=.*\d).+$/.test(this.password)) {
      promptAction.showToast({ message: '密码需包含字母和数字' });
      return false;
    }
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码输入不一致' });
      return false;
    }
    return true;
  }

  async handleRegister(): Promise<void> {
    if (!this.validateForm()) {
      return;
    }

    this.isLoading = true;
    try {
      const registerData: RegisterRequest = {
        username: this.username,
        phone: this.phone,
        password: this.password
      };
      const response = await HttpUtil.post('/api/auth/register', registerData);

      if (response.success && response.data) {
        const data = response.data as LoginResponse;
        const store = await preferences.getPreferences(this.context, 'shijitong_prefs');
        await store.put(StorageKeys.TOKEN, data.token);
        await store.put(StorageKeys.USER_INFO, JSON.stringify(data.userInfo));
        await store.flush();

        AppStorage.setOrCreate<string>(StorageKeys.TOKEN, data.token);
        AppStorage.setOrCreate<string>(StorageKeys.USER_INFO, JSON.stringify(data.userInfo));

        promptAction.showToast({ message: '注册成功' });
        router.replaceUrl({ url: RouterPaths.MAIN });
      } else {
        promptAction.showToast({ message: response.message || '注册失败' });
      }
    } catch (error) {
      console.error('[Register] Error:', JSON.stringify(error));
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

        Text('注册账户')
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

      // 装饰图案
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
        // 用户名
        Column() {
          Text('用户名')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入用户名', text: this.username })
            .width('100%')
            .height(50)
            .fontSize(16)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.username = value;
            })
        }
        .width('100%')
        .margin({ bottom: 20 })

        // 手机号
        Column() {
          Text('手机号')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入手机号', text: this.phone })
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

        // 密码
        Column() {
          Text('密码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '6-16位，包含字母和数字', text: this.password })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(InputType.Password)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.password = value;
            })
        }
        .width('100%')
        .margin({ bottom: 20 })

        // 确认密码
        Column() {
          Text('确认密码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请再次输入密码', text: this.confirmPassword })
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

        // 注册按钮
        Button(this.isLoading ? '注册中...' : '注册')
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
          .onClick(() => this.handleRegister())

        // 登录链接
        Row() {
          Text('已有账户? ')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
          Text('立即登录')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(DunhuangColors.ACCENT)
            .onClick(() => router.back())
        }
        .margin({ top: 24 })
      }
      .width('100%')
      .padding({ left: 32, right: 32 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
