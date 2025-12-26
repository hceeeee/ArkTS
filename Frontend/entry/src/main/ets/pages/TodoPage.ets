import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { DunhuangColors, RouterPaths } from '../common/Constants';
import { HttpUtil, HttpResponse } from '../common/HttpUtil';
import { Todo, EmptyRequest } from '../model/Models';

@Component
export struct TodoPage {
  @Link @Watch('onRefresh') refreshFlag: number;
  @State todos: Todo[] = [];
  @State uncompletedTodos: Todo[] = [];
  @State completedTodos: Todo[] = [];
  @State isLoading: boolean = true;

  aboutToAppear(): void {
    this.loadTodos();
  }

  onRefresh(): void {
    this.loadTodos();
  }

  async loadTodos(): Promise<void> {
    this.isLoading = true;
    try {
      const response = await HttpUtil.get('/api/todos');
      if (response.success && response.data) {
        this.todos = response.data as Todo[];
        this.uncompletedTodos = this.todos.filter((t: Todo) => !t.completed);
        this.completedTodos = this.todos.filter((t: Todo) => t.completed);
      }
    } catch (error) {
      console.error('[Todo] Load error:', JSON.stringify(error));
    } finally {
      this.isLoading = false;
    }
  }

  async toggleTodo(todo: Todo): Promise<void> {
    try {
      const emptyBody: EmptyRequest = {};
      const response: HttpResponse = await HttpUtil.put(`/api/todos/${todo.id}/toggle`, emptyBody);
      if (response.success) {
        this.loadTodos();
      } else {
        promptAction.showToast({ message: response.message || '操作失败' });
      }
    } catch (error) {
      console.error('[Todo] Toggle error:', JSON.stringify(error));
      promptAction.showToast({ message: '操作失败' });
    }
  }

  async deleteTodo(todo: Todo): Promise<void> {
    try {
      const response = await HttpUtil.delete(`/api/todos/${todo.id}`);
      if (response.success) {
        promptAction.showToast({ message: '删除成功' });
        this.loadTodos();
      } else {
        promptAction.showToast({ message: response.message || '删除失败' });
      }
    } catch (error) {
      console.error('[Todo] Delete error:', JSON.stringify(error));
      promptAction.showToast({ message: '删除失败' });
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
      // 顶部标题栏
      Row() {
        Text('待办事项')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(DunhuangColors.TEXT_PRIMARY)

        Image($r('app.media.ic_add'))
          .width(28)
          .height(28)
          .fillColor(DunhuangColors.PRIMARY)
          .onClick(() => {
            router.pushUrl({
              url: RouterPaths.TODO_DETAIL,
              params: { isEdit: false }
            });
          })
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 20, right: 20 })

      // 待办列表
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
      } else if (this.todos.length === 0) {
        Column() {
          Text('✅')
            .fontSize(60)
          Text('暂无待办事项')
            .fontSize(16)
            .fontColor(DunhuangColors.TEXT_LIGHT)
            .margin({ top: 16 })
          Text('点击右上角 + 创建新待办')
            .fontSize(13)
            .fontColor(DunhuangColors.TEXT_LIGHT)
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // 未完成区域
            if (this.uncompletedTodos.length > 0) {
              Column() {
                Row() {
                  Text('未完成')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(DunhuangColors.TEXT_SECONDARY)
                  Text(`${this.uncompletedTodos.length}`)
                    .fontSize(13)
                    .fontColor(DunhuangColors.WHITE)
                    .backgroundColor(DunhuangColors.PRIMARY)
                    .borderRadius(10)
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .margin({ left: 8 })
                }
                .width('100%')
                .padding({ left: 20, right: 20, bottom: 12 })

                ForEach(this.uncompletedTodos, (todo: Todo) => {
                  this.TodoItem(todo)
                })
              }
              .width('100%')
            }

            // 已完成区域
            if (this.completedTodos.length > 0) {
              Column() {
                Row() {
                  Text('已完成')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(DunhuangColors.TEXT_SECONDARY)
                  Text(`${this.completedTodos.length}`)
                    .fontSize(13)
                    .fontColor(DunhuangColors.WHITE)
                    .backgroundColor(DunhuangColors.SUCCESS)
                    .borderRadius(10)
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .margin({ left: 8 })
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 20, bottom: 12 })

                ForEach(this.completedTodos, (todo: Todo) => {
                  this.TodoItem(todo)
                })
              }
              .width('100%')
            }
          }
          .width('100%')
          .padding({ bottom: 20 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }

  @Builder
  TodoItem(todo: Todo) {
    Row() {
      // 复选框
      Image(todo.completed ? $r('app.media.ic_checked') : $r('app.media.ic_uncheck'))
        .width(24)
        .height(24)
        .fillColor(todo.completed ? DunhuangColors.SUCCESS : DunhuangColors.TEXT_LIGHT)
        .onClick(() => {
          this.toggleTodo(todo);
        })

      // 内容区域
      Column() {
        Text(todo.content)
          .fontSize(15)
          .fontColor(todo.completed ? DunhuangColors.TEXT_LIGHT : DunhuangColors.TEXT_PRIMARY)
          .decoration({ type: todo.completed ? TextDecorationType.LineThrough : TextDecorationType.None })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(this.getPriorityText(todo.priority))
            .fontSize(11)
            .fontColor(DunhuangColors.WHITE)
            .backgroundColor(this.getPriorityColor(todo.priority))
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .opacity(todo.completed ? 0.5 : 1)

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

      // 删除按钮
      Image($r('app.media.ic_delete'))
        .width(20)
        .height(20)
        .fillColor(DunhuangColors.TEXT_LIGHT)
        .onClick(() => {
          AlertDialog.show({
            title: '确认删除',
            message: '确定要删除这条待办吗？',
            primaryButton: {
              value: '取消',
              action: () => {}
            },
            secondaryButton: {
              value: '删除',
              fontColor: DunhuangColors.ERROR,
              action: () => {
                this.deleteTodo(todo);
              }
            }
          });
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(DunhuangColors.CARD_BG)
    .borderRadius(12)
    .margin({ left: 20, right: 20, bottom: 10 })
    .onClick(() => {
      router.pushUrl({
        url: RouterPaths.TODO_DETAIL,
        params: { todo: todo, isEdit: true }
      });
    })
  }
}
