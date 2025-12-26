import router from '@ohos.router';
import { DunhuangColors, StorageKeys, RouterPaths, ApiConfig } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { SplashData } from '../model/Models';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct SplashPage {
  @State countdown: number = 3;
  @State isLoading: boolean = true;
  @State splashImageUrl: string = '';
  private timer: number = -1;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.loadSplashImage();
    this.startCountdown();
  }

  async loadSplashImage(): Promise<void> {
    try {
      const response = await HttpUtil.get('/api/splash/image');
      if (response.success && response.data) {
        const data = response.data as SplashData;
        if (data.imageUrl) {
          this.splashImageUrl = data.imageUrl.startsWith('http')
            ? data.imageUrl
            : `${ApiConfig.BASE_URL}${data.imageUrl}`;
        }
      }
    } catch (error) {
      console.error('[Splash] Load image error:', JSON.stringify(error));
    }
  }

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  startCountdown(): void {
    this.isLoading = false;
    this.timer = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        clearInterval(this.timer);
        this.navigateNext();
      }
    }, 1000);
  }

  async navigateNext(): Promise<void> {
    try {
      const store = await preferences.getPreferences(this.context, 'shijitong_prefs');
      const isFirstLaunch = await store.get(StorageKeys.IS_FIRST_LAUNCH, true) as boolean;
      const token = await store.get(StorageKeys.TOKEN, '') as string;

      if (isFirstLaunch) {
        await store.put(StorageKeys.IS_FIRST_LAUNCH, false);
        await store.flush();
        router.replaceUrl({ url: RouterPaths.GUIDE });
      } else if (token) {
        AppStorage.setOrCreate<string>(StorageKeys.TOKEN, token);
        router.replaceUrl({ url: RouterPaths.MAIN });
      } else {
        router.replaceUrl({ url: RouterPaths.LOGIN });
      }
    } catch (error) {
      console.error('[Splash] Error:', JSON.stringify(error));
      router.replaceUrl({ url: RouterPaths.LOGIN });
    }
  }

  skipCountdown(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
    this.navigateNext();
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      // 背景层
      Stack() {
        // 服务端背景图片（如果有）
        if (this.splashImageUrl) {
          Image(this.splashImageUrl)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
        }

        // 渐变遮罩层
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [
              [DunhuangColors.SECONDARY, 0.0],
              [DunhuangColors.BACKGROUND_DARK, 0.5],
              [DunhuangColors.ACCENT, 1.0]
            ]
          })
          .opacity(this.splashImageUrl ? 0.7 : 1)

        // 内容层
        Column() {
          // 顶部装饰区域
          Column() {
            Image($r('app.media.ic_dunhuang_pattern'))
              .width(150)
              .height(150)
              .opacity(0.3)
          }
          .width('100%')
          .height('30%')
          .justifyContent(FlexAlign.Center)

          // 中间Logo和标题区域
          Column() {
            Column() {
              Text('事')
                .fontSize(48)
                .fontWeight(FontWeight.Bold)
                .fontColor(DunhuangColors.WHITE)
            }
            .width(100)
            .height(100)
            .backgroundColor(DunhuangColors.PRIMARY)
            .borderRadius(20)
            .justifyContent(FlexAlign.Center)
            .shadow({
              radius: 20,
              color: 'rgba(0,0,0,0.3)',
              offsetX: 0,
              offsetY: 10
            })

            Text('事记通')
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor(DunhuangColors.WHITE)
              .margin({ top: 24 })

            Text('一站式笔记与任务管理')
              .fontSize(16)
              .fontColor(DunhuangColors.WHITE)
              .opacity(0.8)
              .margin({ top: 12 })
          }
          .width('100%')
          .height('40%')
          .justifyContent(FlexAlign.Center)

          // 底部装饰
          Column() {
            Row() {
              ForEach([1, 2, 3, 4, 5], (item: number) => {
                Column()
                  .width(8)
                  .height(8)
                  .backgroundColor(DunhuangColors.PRIMARY)
                  .borderRadius(4)
                  .opacity(0.6)
                  .margin({ left: 8, right: 8 })
              })
            }
            .margin({ bottom: 40 })

            Text('事记通 - 传承千年美学')
              .fontSize(12)
              .fontColor(DunhuangColors.WHITE)
              .opacity(0.6)
          }
          .width('100%')
          .height('30%')
          .justifyContent(FlexAlign.End)
          .padding({ bottom: 60 })
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height('100%')

      // 跳过按钮
      Button(`跳过 ${this.countdown}s`)
        .fontSize(14)
        .fontColor(DunhuangColors.WHITE)
        .backgroundColor('rgba(255,255,255,0.2)')
        .borderRadius(20)
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .margin({ top: 50, right: 20 })
        .onClick(() => this.skipCountdown())
    }
    .width('100%')
    .height('100%')
  }
}
