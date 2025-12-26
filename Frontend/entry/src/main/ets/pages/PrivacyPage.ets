import router from '@ohos.router';
import { DunhuangColors } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { PrivacyData } from '../model/Models';

@Entry
@Component
struct PrivacyPage {
  @State content: string = '';
  @State isLoading: boolean = true;

  aboutToAppear(): void {
    this.loadPrivacy();
  }

  async loadPrivacy(): Promise<void> {
    try {
      const response = await HttpUtil.get('/api/privacy');
      if (response.success && response.data) {
        const data = response.data as PrivacyData;
        this.content = data.content;
      } else {
        this.content = '加载失败，请稍后重试';
      }
    } catch (error) {
      console.error('[Privacy] Error:', JSON.stringify(error));
      this.content = '网络错误，请稍后重试';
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

        Text('隐私政策')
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
      .backgroundColor(DunhuangColors.BACKGROUND)

      // 内容区域
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(DunhuangColors.PRIMARY)
          Text('加载中...')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Text(this.content)
            .fontSize(15)
            .fontColor(DunhuangColors.TEXT_PRIMARY)
            .lineHeight(26)
            .padding({ left: 20, right: 20, top: 16, bottom: 40 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
