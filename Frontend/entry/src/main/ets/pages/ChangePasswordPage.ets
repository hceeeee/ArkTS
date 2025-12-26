import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { DunhuangColors, StorageKeys, RouterPaths } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { PasswordChangeRequest } from '../model/Models';

@Entry
@Component
struct ChangePasswordPage {
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  async handleChange(): Promise<void> {
    if (!this.oldPassword.trim()) {
      promptAction.showToast({ message: '请输入原密码' });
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
      const changeData: PasswordChangeRequest = {
        oldPassword: this.oldPassword,
        newPassword: this.newPassword
      };
      const response = await HttpUtil.put('/api/user/password', changeData);

      if (response.success) {
        promptAction.showToast({ message: '密码修改成功，请重新登录' });
        
        const store = await preferences.getPreferences(this.context, 'shijitong_prefs');
        await store.delete(StorageKeys.TOKEN);
        await store.delete(StorageKeys.USER_INFO);
        await store.flush();

        AppStorage.delete(StorageKeys.TOKEN);
        AppStorage.delete(StorageKeys.USER_INFO);

        router.replaceUrl({ url: RouterPaths.LOGIN });
      } else {
        promptAction.showToast({ message: response.message || '修改失败' });
      }
    } catch (error) {
      console.error('[ChangePassword] Error:', JSON.stringify(error));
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

        Text('修改密码')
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

      // 表单
      Column() {
        // 原密码
        Column() {
          Text('原密码')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入原密码', text: this.oldPassword })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(InputType.Password)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.oldPassword = value;
            })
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

          TextInput({ placeholder: '6-16位密码', text: this.newPassword })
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

        // 确认新密码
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

        // 提交按钮
        Button(this.isLoading ? '提交中...' : '确认修改')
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
          .onClick(() => this.handleChange())
      }
      .width('100%')
      .padding({ left: 32, right: 32, top: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
