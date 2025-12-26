import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { DunhuangColors, StorageKeys, RouterPaths } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { LoginRequest, LoginResponse } from '../model/Models';

@Entry
@Component
struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  @State rememberPassword: boolean = false;
  @State agreePrivacy: boolean = false;
  @State isLoading: boolean = false;
  @State showPassword: boolean = false;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.loadSavedCredentials();
  }

  async loadSavedCredentials(): Promise<void> {
    try {
      const store = await preferences.getPreferences(this.context, 'shijitong_prefs');
      const remember = await store.get(StorageKeys.REMEMBER_PASSWORD, false) as boolean;
      if (remember) {
        this.rememberPassword = true;
        this.username = await store.get(StorageKeys.SAVED_USERNAME, '') as string;
        this.password = await store.get(StorageKeys.SAVED_PASSWORD, '') as string;
      }
    } catch (error) {
      console.error('[Login] Load credentials error:', JSON.stringify(error));
    }
  }

  async handleLogin(): Promise<void> {
    if (!this.username.trim()) {
      promptAction.showToast({ message: '请输入用户名/手机号' });
      return;
    }
    if (!this.password.trim()) {
      promptAction.showToast({ message: '请输入密码' });
      return;
    }
    if (!this.agreePrivacy) {
      promptAction.showToast({ message: '请阅读并同意隐私政策' });
      return;
    }

    this.isLoading = true;
    try {
      const loginData: LoginRequest = {
        username: this.username,
        password: this.password
      };
      const response = await HttpUtil.post('/api/auth/login', loginData);

      if (response.success && response.data) {
        const data = response.data as LoginResponse;
        const store = await preferences.getPreferences(this.context, 'shijitong_prefs');
        await store.put(StorageKeys.TOKEN, data.token);
        await store.put(StorageKeys.USER_INFO, JSON.stringify(data.userInfo));

        if (this.rememberPassword) {
          await store.put(StorageKeys.REMEMBER_PASSWORD, true);
          await store.put(StorageKeys.SAVED_USERNAME, this.username);
          await store.put(StorageKeys.SAVED_PASSWORD, this.password);
        } else {
          await store.delete(StorageKeys.REMEMBER_PASSWORD);
          await store.delete(StorageKeys.SAVED_USERNAME);
          await store.delete(StorageKeys.SAVED_PASSWORD);
        }
        await store.flush();

        AppStorage.setOrCreate<string>(StorageKeys.TOKEN, data.token);
        AppStorage.setOrCreate<string>(StorageKeys.USER_INFO, JSON.stringify(data.userInfo));

        promptAction.showToast({ message: '登录成功' });
        router.replaceUrl({ url: RouterPaths.MAIN });
      } else {
        promptAction.showToast({ message: response.message || '登录失败' });
      }
    } catch (error) {
      console.error('[Login] Error:', JSON.stringify(error));
      promptAction.showToast({ message: '网络错误，请重试' });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 顶部装饰
      Column() {
        Image($r('app.media.ic_dunhuang_pattern'))
          .width(120)
          .height(120)
          .opacity(0.15)
      }
      .width('100%')
      .height(150)
      .justifyContent(FlexAlign.Center)

      // Logo和标题
      Column() {
        Column() {
          Text('事')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor(DunhuangColors.WHITE)
        }
        .width(80)
        .height(80)
        .backgroundColor(DunhuangColors.PRIMARY)
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
        .shadow({
          radius: 15,
          color: 'rgba(212,180,131,0.4)',
          offsetX: 0,
          offsetY: 8
        })

        Text('欢迎回来')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(DunhuangColors.TEXT_PRIMARY)
          .margin({ top: 20 })

        Text('登录您的账户继续使用')
          .fontSize(14)
          .fontColor(DunhuangColors.TEXT_SECONDARY)
          .margin({ top: 8 })
      }
      .margin({ bottom: 40 })

      // 输入表单
      Column() {
        // 用户名输入
        Column() {
          Text('用户名/手机号')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入用户名或手机号', text: this.username })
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

        // 密码输入
        Column() {
          Text('密码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入密码', text: this.password })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(this.showPassword ? InputType.Normal : InputType.Password)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.password = value;
            })
        }
        .width('100%')
        .margin({ bottom: 16 })

        // 记住密码和忘记密码
        Row() {
          Row() {
            Checkbox()
              .select(this.rememberPassword)
              .selectedColor(DunhuangColors.PRIMARY)
              .width(18)
              .height(18)
              .onChange((value: boolean) => {
                this.rememberPassword = value;
              })
            Text('记住密码')
              .fontSize(14)
              .fontColor(DunhuangColors.TEXT_SECONDARY)
              .margin({ left: 6 })
          }

          Text('忘记密码?')
            .fontSize(14)
            .fontColor(DunhuangColors.ACCENT)
            .onClick(() => {
              router.pushUrl({ url: RouterPaths.FORGOT_PASSWORD });
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 30 })

        // 登录按钮
        Button(this.isLoading ? '登录中...' : '登录')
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
          .onClick(() => this.handleLogin())

        // 注册链接
        Row() {
          Text('还没有账户? ')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
          Text('立即注册')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(DunhuangColors.ACCENT)
            .onClick(() => {
              router.pushUrl({ url: RouterPaths.REGISTER });
            })
        }
        .margin({ top: 24 })

        // 隐私政策
        Row() {
          Checkbox()
            .select(this.agreePrivacy)
            .selectedColor(DunhuangColors.PRIMARY)
            .width(16)
            .height(16)
            .onChange((value: boolean) => {
              this.agreePrivacy = value;
            })
          Text('我已阅读并同意')
            .fontSize(12)
            .fontColor(DunhuangColors.TEXT_LIGHT)
            .margin({ left: 6 })
          Text('《隐私政策》')
            .fontSize(12)
            .fontColor(DunhuangColors.ACCENT)
            .onClick(() => {
              router.pushUrl({ url: RouterPaths.PRIVACY });
            })
        }
        .margin({ top: 40 })
      }
      .width('100%')
      .padding({ left: 32, right: 32 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
