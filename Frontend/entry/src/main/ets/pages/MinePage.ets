import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import util from '@ohos.util';
import { DunhuangColors, StorageKeys, RouterPaths, ApiConfig } from '../common/Constants';
import { HttpUtil, HttpResponse } from '../common/HttpUtil';
import { UserInfo, AvatarUploadRequest, EmptyRequest } from '../model/Models';

interface AvatarResponse {
  avatar: string;
}

@Component
export struct MinePage {
  @State userInfo: UserInfo | null = null;
  @State isLoading: boolean = true;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.loadUserInfo();
  }

  async loadUserInfo(): Promise<void> {
    try {
      const response = await HttpUtil.get('/api/user/info');
      if (response.success && response.data) {
        this.userInfo = response.data as UserInfo;
      }
    } catch (error) {
      console.error('[Mine] Load user error:', JSON.stringify(error));
    } finally {
      this.isLoading = false;
    }
  }

  async selectAndUploadAvatar(): Promise<void> {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });

      if (result.photoUris && result.photoUris.length > 0) {
        const photoUri = result.photoUris[0];
        await this.uploadAvatar(photoUri);
      }
    } catch (error) {
      console.error('[Avatar] Select error:', JSON.stringify(error));
      promptAction.showToast({ message: '选择图片失败' });
    }
  }

  async uploadAvatar(photoUri: string): Promise<void> {
    try {
      const file = await fs.open(photoUri, fs.OpenMode.READ_ONLY);
      const stat = await fs.stat(file.fd);
      const buffer = new ArrayBuffer(stat.size);
      await fs.read(file.fd, buffer);
      await fs.close(file.fd);

      const base64Helper = new util.Base64Helper();
      const base64String = base64Helper.encodeToStringSync(new Uint8Array(buffer));

      const uploadData: AvatarUploadRequest = {
        avatar: `data:image/jpeg;base64,${base64String}`
      };

      const response = await HttpUtil.put('/api/user/avatar', uploadData);
      if (response.success && response.data) {
        const data = response.data as AvatarResponse;
        if (this.userInfo) {
          this.userInfo = {
            id: this.userInfo.id,
            username: this.userInfo.username,
            phone: this.userInfo.phone,
            avatar: data.avatar
          };
        }
        promptAction.showToast({ message: '头像更新成功' });
      } else {
        promptAction.showToast({ message: response.message || '上传失败' });
      }
    } catch (error) {
      console.error('[Avatar] Upload error:', JSON.stringify(error));
      promptAction.showToast({ message: '上传失败' });
    }
  }

  async handleLogout(): Promise<void> {
    AlertDialog.show({
      title: '退出登录',
      message: '确定要退出登录吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '退出',
        fontColor: DunhuangColors.ERROR,
        action: async () => {
          try {
            const emptyBody: EmptyRequest = {};
            await HttpUtil.post('/api/auth/logout', emptyBody);
            const store = await preferences.getPreferences(this.context, 'shijitong_prefs');
            await store.delete(StorageKeys.TOKEN);
            await store.delete(StorageKeys.USER_INFO);
            await store.flush();

            AppStorage.delete(StorageKeys.TOKEN);
            AppStorage.delete(StorageKeys.USER_INFO);

            router.replaceUrl({ url: RouterPaths.LOGIN });
          } catch (error) {
            console.error('[Logout] Error:', JSON.stringify(error));
            router.replaceUrl({ url: RouterPaths.LOGIN });
          }
        }
      }
    });
  }

  build() {
    Column() {
      // 顶部用户信息区域
      Column() {
        Row() {
          // 头像
          Stack() {
            if (this.userInfo?.avatar) {
              Image(ApiConfig.BASE_URL + this.userInfo.avatar)
                .width(80)
                .height(80)
                .borderRadius(40)
                .objectFit(ImageFit.Cover)
            } else {
              Column() {
                Text(this.userInfo?.username?.charAt(0) || '用')
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(DunhuangColors.WHITE)
              }
              .width(80)
              .height(80)
              .backgroundColor(DunhuangColors.PRIMARY)
              .borderRadius(40)
              .justifyContent(FlexAlign.Center)
            }

            // 相机图标
            Column() {
              Image($r('app.media.ic_camera'))
                .width(16)
                .height(16)
                .fillColor(DunhuangColors.WHITE)
            }
            .width(28)
            .height(28)
            .backgroundColor(DunhuangColors.SECONDARY)
            .borderRadius(14)
            .justifyContent(FlexAlign.Center)
            .position({ x: 56, y: 56 })
          }
          .width(80)
          .height(80)
          .onClick(() => this.selectAndUploadAvatar())

          Column() {
            Text(this.userInfo?.username || '用户')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(DunhuangColors.WHITE)

            Text(this.userInfo?.phone || '')
              .fontSize(14)
              .fontColor(DunhuangColors.WHITE)
              .opacity(0.8)
              .margin({ top: 6 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 20 })
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 60, bottom: 30 })
      }
      .width('100%')
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [
          [DunhuangColors.SECONDARY, 0.0],
          [DunhuangColors.PRIMARY, 1.0]
        ]
      })
      .borderRadius({ bottomLeft: 24, bottomRight: 24 })

      // 功能列表
      Column() {
        this.MenuItem('修改头像', $r('app.media.ic_camera'), () => {
          this.selectAndUploadAvatar();
        })

        this.MenuItem('修改密码', $r('app.media.ic_password'), () => {
          router.pushUrl({ url: RouterPaths.CHANGE_PASSWORD });
        })

        this.MenuItem('关于我们', $r('app.media.ic_about'), () => {
          router.pushUrl({ url: RouterPaths.ABOUT });
        })

        this.MenuItem('退出登录', $r('app.media.ic_logout'), () => {
          this.handleLogout();
        }, true)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 24 })

      // 底部版本信息
      Column() {
        Text('事记通 v1.0.0')
          .fontSize(12)
          .fontColor(DunhuangColors.TEXT_LIGHT)
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
      .padding({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }

  @Builder
  MenuItem(title: string, icon: Resource, onClick: () => void, isDanger: boolean = false) {
    Row() {
      Image(icon)
        .width(22)
        .height(22)
        .fillColor(isDanger ? DunhuangColors.ERROR : DunhuangColors.TEXT_PRIMARY)

      Text(title)
        .fontSize(16)
        .fontColor(isDanger ? DunhuangColors.ERROR : DunhuangColors.TEXT_PRIMARY)
        .margin({ left: 14 })
        .layoutWeight(1)

      Image($r('app.media.ic_arrow_right'))
        .width(18)
        .height(18)
        .fillColor(DunhuangColors.TEXT_LIGHT)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(DunhuangColors.CARD_BG)
    .borderRadius(12)
    .margin({ bottom: 12 })
    .onClick(onClick)
  }
}
