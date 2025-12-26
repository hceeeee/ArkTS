import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { DunhuangColors } from '../common/Constants';
import { HttpUtil, HttpResponse } from '../common/HttpUtil';
import { Todo, TodoRequest } from '../model/Models';

interface RouterParams {
  todo?: Todo;
  isEdit: boolean;
}

@Entry
@Component
struct TodoDetailPage {
  @State content: string = '';
  @State priority: string = 'medium';
  @State dueDate: string = '';
  @State isEdit: boolean = false;
  @State todoId: string = '';
  @State completed: boolean = false;
  @State isSaving: boolean = false;
  @State showDatePicker: boolean = false;
  @State selectedDate: Date = new Date();

  aboutToAppear(): void {
    const params = router.getParams() as RouterParams;
    if (params) {
      this.isEdit = params.isEdit;
      if (params.todo) {
        this.todoId = params.todo.id;
        this.content = params.todo.content;
        this.priority = params.todo.priority;
        this.completed = params.todo.completed;
        if (params.todo.dueDate) {
          this.dueDate = params.todo.dueDate.split('T')[0];
          this.selectedDate = new Date(params.todo.dueDate);
        }
      }
    }
  }

  async saveTodo(): Promise<void> {
    if (!this.content.trim()) {
      promptAction.showToast({ message: '请输入待办内容' });
      return;
    }

    this.isSaving = true;
    try {
      const todoData: TodoRequest = {
        content: this.content,
        priority: this.priority,
        dueDate: this.dueDate || null,
        completed: this.completed
      };

      let response: HttpResponse;
      if (this.isEdit && this.todoId) {
        response = await HttpUtil.put(`/api/todos/${this.todoId}`, todoData);
      } else {
        response = await HttpUtil.post('/api/todos', todoData);
      }

      if (response.success) {
        promptAction.showToast({ message: this.isEdit ? '更新成功' : '创建成功' });
        router.back();
      } else {
        promptAction.showToast({ message: response.message || '保存失败' });
      }
    } catch (error) {
      console.error('[TodoDetail] Save error:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败' });
    } finally {
      this.isSaving = false;
    }
  }

  async deleteTodo(): Promise<void> {
    if (!this.todoId) return;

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
        action: async () => {
          try {
            const response = await HttpUtil.delete(`/api/todos/${this.todoId}`);
            if (response.success) {
              promptAction.showToast({ message: '删除成功' });
              router.back();
            } else {
              promptAction.showToast({ message: response.message || '删除失败' });
            }
          } catch (error) {
            console.error('[TodoDetail] Delete error:', JSON.stringify(error));
            promptAction.showToast({ message: '删除失败' });
          }
        }
      }
    });
  }

  getPriorityColor(p: string): string {
    if (p === 'high') return DunhuangColors.PRIORITY_HIGH;
    if (p === 'medium') return DunhuangColors.PRIORITY_MEDIUM;
    return DunhuangColors.PRIORITY_LOW;
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor(DunhuangColors.TEXT_PRIMARY)
          .onClick(() => router.back())

        Text(this.isEdit ? '编辑待办' : '新建待办')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(DunhuangColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Row() {
          if (this.isEdit) {
            Image($r('app.media.ic_delete'))
              .width(22)
              .height(22)
              .fillColor(DunhuangColors.ERROR)
              .margin({ right: 16 })
              .onClick(() => this.deleteTodo())
          }

          Text(this.isSaving ? '保存中' : '保存')
            .fontSize(15)
            .fontColor(DunhuangColors.PRIMARY)
            .fontWeight(FontWeight.Medium)
            .onClick(() => this.saveTodo())
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })

      Scroll() {
        Column() {
          // 内容输入
          Column() {
            Text('待办内容')
              .fontSize(14)
              .fontColor(DunhuangColors.TEXT_SECONDARY)
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 10 })

            TextArea({ placeholder: '请输入待办内容', text: this.content })
              .width('100%')
              .height(120)
              .fontSize(16)
              .backgroundColor(DunhuangColors.CARD_BG)
              .borderRadius(12)
              .padding(16)
              .placeholderColor(DunhuangColors.TEXT_LIGHT)
              .onChange((value: string) => {
                this.content = value;
              })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 20 })

          // 优先级选择
          Column() {
            Text('优先级')
              .fontSize(14)
              .fontColor(DunhuangColors.TEXT_SECONDARY)
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 10 })

            Row() {
              ForEach(['high', 'medium', 'low'], (p: string) => {
                Column() {
                  Text(p === 'high' ? '高' : (p === 'medium' ? '中' : '低'))
                    .fontSize(15)
                    .fontColor(this.priority === p ? DunhuangColors.WHITE : this.getPriorityColor(p))
                }
                .width(80)
                .height(44)
                .backgroundColor(this.priority === p ? this.getPriorityColor(p) : DunhuangColors.CARD_BG)
                .borderRadius(22)
                .border({
                  width: this.priority === p ? 0 : 1,
                  color: this.getPriorityColor(p)
                })
                .justifyContent(FlexAlign.Center)
                .margin({ right: 12 })
                .onClick(() => {
                  this.priority = p;
                })
              })
            }
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 24 })

          // 截止日期
          Column() {
            Text('截止日期')
              .fontSize(14)
              .fontColor(DunhuangColors.TEXT_SECONDARY)
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 10 })

            Row() {
              Text(this.dueDate || '选择日期')
                .fontSize(16)
                .fontColor(this.dueDate ? DunhuangColors.TEXT_PRIMARY : DunhuangColors.TEXT_LIGHT)
                .layoutWeight(1)

              if (this.dueDate) {
                Text('清除')
                  .fontSize(14)
                  .fontColor(DunhuangColors.ERROR)
                  .onClick(() => {
                    this.dueDate = '';
                  })
              }
            }
            .width('100%')
            .height(50)
            .backgroundColor(DunhuangColors.CARD_BG)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .onClick(() => {
              this.showDatePicker = true;
            })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 24 })
        }
        .width('100%')
      }
      .layoutWeight(1)

      // 日期选择器
      if (this.showDatePicker) {
        Column() {
          Row() {
            Text('取消')
              .fontSize(16)
              .fontColor(DunhuangColors.TEXT_SECONDARY)
              .onClick(() => {
                this.showDatePicker = false;
              })

            Text('确定')
              .fontSize(16)
              .fontColor(DunhuangColors.PRIMARY)
              .onClick(() => {
                const year = this.selectedDate.getFullYear();
                const month = String(this.selectedDate.getMonth() + 1).padStart(2, '0');
                const day = String(this.selectedDate.getDate()).padStart(2, '0');
                this.dueDate = `${year}-${month}-${day}`;
                this.showDatePicker = false;
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .padding({ left: 20, right: 20, top: 16, bottom: 16 })

          DatePicker({
            start: new Date('2020-01-01'),
            end: new Date('2030-12-31'),
            selected: this.selectedDate
          })
            .onChange((value: DatePickerResult) => {
              const year: number = value.year ?? 2024;
              const month: number = value.month ?? 0;
              const day: number = value.day ?? 1;
              this.selectedDate = new Date(year, month, day);
            })
        }
        .width('100%')
        .backgroundColor(DunhuangColors.CARD_BG)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
