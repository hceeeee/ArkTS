import router from '@ohos.router';
import { DunhuangColors, RouterPaths } from '../common/Constants';

interface GuideItem {
  title: string;
  description: string;
  icon: string;
}

@Entry
@Component
struct GuidePage {
  @State currentIndex: number = 0;
  private swiperController: SwiperController = new SwiperController();

  private guideItems: GuideItem[] = [
    {
      title: '云笔记',
      description: '随时随地记录灵感\n多端同步，永不丢失',
      icon: '记'
    },
    {
      title: '待办事项',
      description: '高效管理每日任务\n优先级分类，一目了然',
      icon: '事'
    },
    {
      title: '一站整合',
      description: '笔记与待办完美融合\n开启高效生活新方式',
      icon: '通'
    }
  ];

  build() {
    Column() {
      Swiper(this.swiperController) {
        ForEach(this.guideItems, (item: GuideItem, index: number) => {
          Column() {
            // 顶部装饰
            Row() {
              ForEach([1, 2, 3], () => {
                Column()
                  .width(40)
                  .height(2)
                  .backgroundColor(DunhuangColors.PRIMARY)
                  .opacity(0.3)
                  .margin({ left: 4, right: 4 })
              })
            }
            .margin({ top: 60 })

            // 图标区域
            Column() {
              Column() {
                Text(item.icon)
                  .fontSize(72)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(DunhuangColors.WHITE)
              }
              .width(160)
              .height(160)
              .backgroundColor(DunhuangColors.PRIMARY)
              .borderRadius(80)
              .justifyContent(FlexAlign.Center)
              .shadow({
                radius: 30,
                color: 'rgba(212,180,131,0.4)',
                offsetX: 0,
                offsetY: 15
              })

              // 装饰圆环
              Column()
                .width(200)
                .height(200)
                .borderRadius(100)
                .border({
                  width: 2,
                  color: DunhuangColors.SECONDARY,
                  style: BorderStyle.Dashed
                })
                .position({ x: -20, y: -20 })
                .opacity(0.5)
            }
            .width(160)
            .height(160)
            .margin({ top: 80 })

            // 标题
            Text(item.title)
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor(DunhuangColors.TEXT_PRIMARY)
              .margin({ top: 60 })

            // 描述
            Text(item.description)
              .fontSize(16)
              .fontColor(DunhuangColors.TEXT_SECONDARY)
              .textAlign(TextAlign.Center)
              .lineHeight(28)
              .margin({ top: 20 })

            // 底部按钮（仅最后一页显示）
            if (index === this.guideItems.length - 1) {
              Button('立即体验')
                .width('80%')
                .height(50)
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor(DunhuangColors.WHITE)
                .backgroundColor(DunhuangColors.PRIMARY)
                .borderRadius(25)
                .margin({ top: 80 })
                .shadow({
                  radius: 15,
                  color: 'rgba(212,180,131,0.4)',
                  offsetX: 0,
                  offsetY: 8
                })
                .onClick(() => {
                  router.replaceUrl({ url: RouterPaths.LOGIN });
                })
            }
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Center)
        })
      }
      .index(this.currentIndex)
      .loop(false)
      .indicator(
        new DotIndicator()
          .color(DunhuangColors.DIVIDER)
          .selectedColor(DunhuangColors.PRIMARY)
          .itemWidth(8)
          .itemHeight(8)
          .selectedItemWidth(24)
          .selectedItemHeight(8)
      )
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
