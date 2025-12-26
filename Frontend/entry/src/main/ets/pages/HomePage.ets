import router from '@ohos.router';
import { DunhuangColors, RouterPaths } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { Todo, Note, HomeOverview } from '../model/Models';

@Component
export struct HomePage {
  @Link @Watch('onRefresh') refreshFlag: number;
  switchTab: (index: number) => void = () => {};
  @State todayTodos: Todo[] = [];
  @State recentNotes: Note[] = [];
  @State isLoading: boolean = true;
  @State currentDate: string = '';

  aboutToAppear(): void {
    this.updateDate();
    this.loadData();
  }

  onRefresh(): void {
    this.loadData();
  }

  updateDate(): void {
    const now = new Date();
    const weekDays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const month = now.getMonth() + 1;
    const day = now.getDate();
    const weekDay = weekDays[now.getDay()];
    this.currentDate = `${month}月${day}日 ${weekDay}`;
  }

  async loadData(): Promise<void> {
    this.isLoading = true;
    try {
      const response = await HttpUtil.get('/api/home/overview');
      if (response.success && response.data) {
        const data = response.data as HomeOverview;
        this.todayTodos = data.todayTodos || [];
        this.recentNotes = data.recentNotes || [];
      }
    } catch (error) {
      console.error('[Home] Load error:', JSON.stringify(error));
    } finally {
      this.isLoading = false;
    }
  }

  getPriorityColor(priority: string): string {
    if (priority === 'high') return DunhuangColors.PRIORITY_HIGH;
    if (priority === 'medium') return DunhuangColors.PRIORITY_MEDIUM;
    return DunhuangColors.PRIORITY_LOW;
  }

  getPriorityText(priority: string): string {
    if (priority === 'high') return '高';
    if (priority === 'medium') return '中';
    return '低';
  }

  build() {
    Column() {
      // 顶部欢迎区域
      Column() {
        Row() {
          Column() {
            Text('今日事记')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor(DunhuangColors.WHITE)
            Text(this.currentDate)
              .fontSize(14)
              .fontColor(DunhuangColors.WHITE)
              .opacity(0.8)
              .margin({ top: 6 })
          }
          .alignItems(HorizontalAlign.Start)

          Image($r('app.media.ic_dunhuang_pattern'))
            .width(60)
            .height(60)
            .opacity(0.3)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ left: 20, right: 20, top: 50, bottom: 20 })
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

      // 内容区域
      Scroll() {
        Column() {
          // 今日待办区域
          Column() {
            Row() {
              Row() {
                Column()
                  .width(4)
                  .height(18)
                  .backgroundColor(DunhuangColors.PRIMARY)
                  .borderRadius(2)
                Text('待办事项')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(DunhuangColors.TEXT_PRIMARY)
                  .margin({ left: 10 })
              }

              Text('查看全部')
                .fontSize(13)
                .fontColor(DunhuangColors.ACCENT)
                .onClick(() => {
                  this.switchTab(2); // 切换到待办Tab
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .padding({ left: 20, right: 20 })

            if (this.todayTodos.length === 0) {
              Column() {
                Text('📋')
                  .fontSize(40)
                Text('暂无待办事项')
                  .fontSize(14)
                  .fontColor(DunhuangColors.TEXT_LIGHT)
                  .margin({ top: 8 })
              }
              .width('100%')
              .height(120)
              .justifyContent(FlexAlign.Center)
              .backgroundColor(DunhuangColors.CARD_BG)
              .borderRadius(16)
              .margin({ left: 20, right: 20, top: 12 })
            } else {
              Column() {
                ForEach(this.todayTodos, (todo: Todo) => {
                  Row() {
                    Column()
                      .width(4)
                      .height('100%')
                      .backgroundColor(this.getPriorityColor(todo.priority))
                      .borderRadius(2)

                    Column() {
                      Text(todo.content)
                        .fontSize(15)
                        .fontColor(DunhuangColors.TEXT_PRIMARY)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      Row() {
                        Text(this.getPriorityText(todo.priority))
                          .fontSize(11)
                          .fontColor(DunhuangColors.WHITE)
                          .backgroundColor(this.getPriorityColor(todo.priority))
                          .borderRadius(4)
                          .padding({ left: 6, right: 6, top: 2, bottom: 2 })

                        if (todo.dueDate) {
                          Text(todo.dueDate.split('T')[0])
                            .fontSize(11)
                            .fontColor(DunhuangColors.TEXT_LIGHT)
                            .margin({ left: 8 })
                        }
                      }
                      .margin({ top: 6 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                    .margin({ left: 12 })
                  }
                  .width('100%')
                  .height(70)
                  .padding({ left: 16, right: 16 })
                  .backgroundColor(DunhuangColors.CARD_BG)
                  .borderRadius(12)
                  .margin({ top: 8 })
                  .onClick(() => {
                    router.pushUrl({
                      url: RouterPaths.TODO_DETAIL,
                      params: { todo: todo, isEdit: true }
                    });
                  })
                })
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 4 })
            }
          }
          .width('100%')
          .margin({ top: 20 })

          // 最近笔记区域
          Column() {
            Row() {
              Row() {
                Column()
                  .width(4)
                  .height(18)
                  .backgroundColor(DunhuangColors.ACCENT)
                  .borderRadius(2)
                Text('最近笔记')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(DunhuangColors.TEXT_PRIMARY)
                  .margin({ left: 10 })
              }

              Text('查看全部')
                .fontSize(13)
                .fontColor(DunhuangColors.ACCENT)
                .onClick(() => {
                  this.switchTab(1); // 切换到笔记Tab
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .padding({ left: 20, right: 20 })

            if (this.recentNotes.length === 0) {
              Column() {
                Text('📝')
                  .fontSize(40)
                Text('暂无笔记')
                  .fontSize(14)
                  .fontColor(DunhuangColors.TEXT_LIGHT)
                  .margin({ top: 8 })
              }
              .width('100%')
              .height(120)
              .justifyContent(FlexAlign.Center)
              .backgroundColor(DunhuangColors.CARD_BG)
              .borderRadius(16)
              .margin({ left: 20, right: 20, top: 12 })
            } else {
              Column() {
                ForEach(this.recentNotes, (note: Note) => {
                  Column() {
                    Text(note.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(DunhuangColors.TEXT_PRIMARY)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .width('100%')

                    Text(note.content)
                      .fontSize(13)
                      .fontColor(DunhuangColors.TEXT_SECONDARY)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .width('100%')
                      .margin({ top: 6 })

                    Text(note.updatedAt.split('T')[0])
                      .fontSize(11)
                      .fontColor(DunhuangColors.TEXT_LIGHT)
                      .margin({ top: 8 })
                      .alignSelf(ItemAlign.End)
                  }
                  .width('100%')
                  .padding(16)
                  .backgroundColor(DunhuangColors.CARD_BG)
                  .borderRadius(12)
                  .margin({ top: 8 })
                  .alignItems(HorizontalAlign.Start)
                  .onClick(() => {
                    router.pushUrl({
                      url: RouterPaths.NOTE_DETAIL,
                      params: { note: note, isEdit: true }
                    });
                  })
                })
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 4 })
            }
          }
          .width('100%')
          .margin({ top: 24, bottom: 20 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
