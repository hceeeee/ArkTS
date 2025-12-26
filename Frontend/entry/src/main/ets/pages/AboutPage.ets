import router from '@ohos.router';
import { DunhuangColors } from '../common/Constants';

@Entry
@Component
struct AboutPage {
  build() {
    Column() {
      // 顶部导航
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor(DunhuangColors.TEXT_PRIMARY)
          .onClick(() => router.back())

        Text('关于我们')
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

      // 内容区域
      Column() {
        // Logo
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
          color: 'rgba(212,180,131,0.4)',
          offsetX: 0,
          offsetY: 10
        })

        Text('事记通')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(DunhuangColors.TEXT_PRIMARY)
          .margin({ top: 24 })

        Text('一站式笔记与任务管理')
          .fontSize(14)
          .fontColor(DunhuangColors.TEXT_SECONDARY)
          .margin({ top: 8 })

        Text('v1.0.0')
          .fontSize(13)
          .fontColor(DunhuangColors.TEXT_LIGHT)
          .margin({ top: 4 })

        // 装饰图案
        Image($r('app.media.ic_dunhuang_pattern'))
          .width(150)
          .height(150)
          .opacity(0.2)
          .margin({ top: 40 })

        // 介绍文字
        Column() {
          Text('设计理念')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(DunhuangColors.TEXT_PRIMARY)
            .margin({ bottom: 12 })

          Text('事记通采用敦煌壁画风格设计，以壁画黄、氧化绿、矿物蓝为主色调，传承千年美学，为您带来独特的视觉体验。')
            .fontSize(14)
            .fontColor(DunhuangColors.TEXT_SECONDARY)
            .lineHeight(24)
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding({ left: 32, right: 32 })
        .margin({ top: 40 })

        // 色彩展示
        Row() {
          Column() {
            Column()
              .width(40)
              .height(40)
              .backgroundColor(DunhuangColors.PRIMARY)
              .borderRadius(20)
            Text('壁画黄')
              .fontSize(11)
              .fontColor(DunhuangColors.TEXT_LIGHT)
              .margin({ top: 6 })
          }
          .margin({ right: 24 })

          Column() {
            Column()
              .width(40)
              .height(40)
              .backgroundColor(DunhuangColors.SECONDARY)
              .borderRadius(20)
            Text('氧化绿')
              .fontSize(11)
              .fontColor(DunhuangColors.TEXT_LIGHT)
              .margin({ top: 6 })
          }
          .margin({ right: 24 })

          Column() {
            Column()
              .width(40)
              .height(40)
              .backgroundColor(DunhuangColors.ACCENT)
              .borderRadius(20)
            Text('矿物蓝')
              .fontSize(11)
              .fontColor(DunhuangColors.TEXT_LIGHT)
              .margin({ top: 6 })
          }
        }
        .margin({ top: 24 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Start)
      .padding({ top: 40 })

      // 底部版权
      Column() {
        Text('© 2024 事记通 All Rights Reserved')
          .fontSize(12)
          .fontColor(DunhuangColors.TEXT_LIGHT)
      }
      .width('100%')
      .padding({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
