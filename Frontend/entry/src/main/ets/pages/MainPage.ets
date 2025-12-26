import { DunhuangColors } from '../common/Constants';
import { HomePage } from './HomePage';
import { NotePage } from './NotePage';
import { TodoPage } from './TodoPage';
import { MinePage } from './MinePage';

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0;
  @State refreshFlag: number = 0;

  // 提供给子组件切换Tab的方法
  switchToTab(index: number): void {
    this.currentIndex = index;
    this.refreshFlag++;
  }

  onPageShow(): void {
    this.refreshFlag++;
  }

  @Builder
  TabBuilder(title: string, icon: Resource, index: number) {
    Column() {
      Image(icon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === index ? DunhuangColors.PRIMARY : DunhuangColors.TEXT_LIGHT)
      Text(title)
        .fontSize(11)
        .fontColor(this.currentIndex === index ? DunhuangColors.PRIMARY : DunhuangColors.TEXT_LIGHT)
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
      TabContent() {
        HomePage({ refreshFlag: $refreshFlag, switchTab: (index: number) => this.switchToTab(index) })
      }
      .tabBar(this.TabBuilder('首页', $r('app.media.ic_home'), 0))

      TabContent() {
        NotePage({ refreshFlag: $refreshFlag })
      }
      .tabBar(this.TabBuilder('笔记', $r('app.media.ic_note'), 1))

      TabContent() {
        TodoPage({ refreshFlag: $refreshFlag })
      }
      .tabBar(this.TabBuilder('待办', $r('app.media.ic_todo'), 2))

      TabContent() {
        MinePage()
      }
      .tabBar(this.TabBuilder('我的', $r('app.media.ic_user'), 3))
    }
    .barHeight(60)
    .barBackgroundColor(DunhuangColors.CARD_BG)
    .onChange((index: number) => {
      if (this.currentIndex !== index) {
        this.currentIndex = index;
        this.refreshFlag++;
      }
    })
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
