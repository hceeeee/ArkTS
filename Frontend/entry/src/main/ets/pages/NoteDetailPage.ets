import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { DunhuangColors } from '../common/Constants';
import { HttpUtil, HttpResponse } from '../common/HttpUtil';
import { Note, NoteRequest } from '../model/Models';

interface RouterParams {
  note?: Note;
  isEdit: boolean;
}

@Entry
@Component
struct NoteDetailPage {
  @State title: string = '';
  @State content: string = '';
  @State isEdit: boolean = false;
  @State noteId: string = '';
  @State isLoading: boolean = false;
  @State isSaving: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as RouterParams;
    if (params) {
      this.isEdit = params.isEdit;
      if (params.note) {
        this.noteId = params.note.id;
        this.title = params.note.title;
        this.content = params.note.content;
      }
    }
  }

  async saveNote(): Promise<void> {
    if (!this.title.trim()) {
      promptAction.showToast({ message: '请输入标题' });
      return;
    }

    this.isSaving = true;
    try {
      const noteData: NoteRequest = {
        title: this.title,
        content: this.content
      };

      let response: HttpResponse;
      if (this.isEdit && this.noteId) {
        response = await HttpUtil.put(`/api/notes/${this.noteId}`, noteData);
      } else {
        response = await HttpUtil.post('/api/notes', noteData);
      }

      if (response.success) {
        promptAction.showToast({ message: this.isEdit ? '更新成功' : '创建成功' });
        router.back();
      } else {
        promptAction.showToast({ message: response.message || '保存失败' });
      }
    } catch (error) {
      console.error('[NoteDetail] Save error:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败' });
    } finally {
      this.isSaving = false;
    }
  }

  async deleteNote(): Promise<void> {
    if (!this.noteId) return;

    AlertDialog.show({
      title: '确认删除',
      message: '确定要删除这条笔记吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: DunhuangColors.ERROR,
        action: async () => {
          try {
            const response = await HttpUtil.delete(`/api/notes/${this.noteId}`);
            if (response.success) {
              promptAction.showToast({ message: '删除成功' });
              router.back();
            } else {
              promptAction.showToast({ message: response.message || '删除失败' });
            }
          } catch (error) {
            console.error('[NoteDetail] Delete error:', JSON.stringify(error));
            promptAction.showToast({ message: '删除失败' });
          }
        }
      }
    });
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

        Text(this.isEdit ? '编辑笔记' : '新建笔记')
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
              .onClick(() => this.deleteNote())
          }

          Text(this.isSaving ? '保存中' : '保存')
            .fontSize(15)
            .fontColor(DunhuangColors.PRIMARY)
            .fontWeight(FontWeight.Medium)
            .onClick(() => this.saveNote())
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })

      // 标题输入
      TextInput({ placeholder: '请输入标题', text: this.title })
        .width('100%')
        .height(56)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .backgroundColor(Color.Transparent)
        .padding({ left: 20, right: 20 })
        .placeholderColor(DunhuangColors.TEXT_LIGHT)
        .onChange((value: string) => {
          this.title = value;
        })

      // 分割线
      Column()
        .width('90%')
        .height(1)
        .backgroundColor(DunhuangColors.DIVIDER)

      // 内容输入
      TextArea({ placeholder: '开始记录...', text: this.content })
        .width('100%')
        .layoutWeight(1)
        .fontSize(16)
        .backgroundColor(Color.Transparent)
        .padding({ left: 20, right: 20, top: 16 })
        .placeholderColor(DunhuangColors.TEXT_LIGHT)
        .onChange((value: string) => {
          this.content = value;
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }
}
