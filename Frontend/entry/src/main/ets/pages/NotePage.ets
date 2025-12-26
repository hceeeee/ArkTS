import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { DunhuangColors, RouterPaths } from '../common/Constants';
import { HttpUtil } from '../common/HttpUtil';
import { Note } from '../model/Models';

@Component
export struct NotePage {
  @Link @Watch('onRefresh') refreshFlag: number;
  @State notes: Note[] = [];
  @State isLoading: boolean = true;
  @State searchText: string = '';
  @State isSearching: boolean = false;

  aboutToAppear(): void {
    this.loadNotes();
  }

  onRefresh(): void {
    this.loadNotes();
  }

  async loadNotes(): Promise<void> {
    this.isLoading = true;
    try {
      const response = await HttpUtil.get('/api/notes');
      if (response.success && response.data) {
        this.notes = response.data as Note[];
      }
    } catch (error) {
      console.error('[Note] Load error:', JSON.stringify(error));
    } finally {
      this.isLoading = false;
    }
  }

  async searchNotes(): Promise<void> {
    if (!this.searchText.trim()) {
      this.loadNotes();
      return;
    }
    this.isSearching = true;
    try {
      const response = await HttpUtil.get(`/api/notes/search?q=${encodeURIComponent(this.searchText)}`);
      if (response.success && response.data) {
        this.notes = response.data as Note[];
      }
    } catch (error) {
      console.error('[Note] Search error:', JSON.stringify(error));
    } finally {
      this.isSearching = false;
    }
  }

  async deleteNote(note: Note): Promise<void> {
    try {
      const response = await HttpUtil.delete(`/api/notes/${note.id}`);
      if (response.success) {
        promptAction.showToast({ message: '删除成功' });
        this.loadNotes();
      } else {
        promptAction.showToast({ message: response.message || '删除失败' });
      }
    } catch (error) {
      console.error('[Note] Delete error:', JSON.stringify(error));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('云笔记')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(DunhuangColors.TEXT_PRIMARY)

        Image($r('app.media.ic_add'))
          .width(28)
          .height(28)
          .fillColor(DunhuangColors.PRIMARY)
          .onClick(() => {
            router.pushUrl({
              url: RouterPaths.NOTE_DETAIL,
              params: { isEdit: false }
            });
          })
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 20, right: 20 })

      // 搜索栏
      Row() {
        Image($r('app.media.ic_search'))
          .width(20)
          .height(20)
          .fillColor(DunhuangColors.TEXT_LIGHT)

        TextInput({ placeholder: '搜索笔记...', text: this.searchText })
          .layoutWeight(1)
          .height(40)
          .fontSize(15)
          .backgroundColor(Color.Transparent)
          .padding({ left: 10 })
          .onChange((value: string) => {
            this.searchText = value;
          })
          .onSubmit(() => {
            this.searchNotes();
          })
      }
      .width('100%')
      .height(44)
      .backgroundColor(DunhuangColors.CARD_BG)
      .borderRadius(22)
      .padding({ left: 16, right: 16 })
      .margin({ left: 20, right: 20, bottom: 16 })

      // 笔记列表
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
      } else if (this.notes.length === 0) {
        Column() {
          Text('📝')
            .fontSize(60)
          Text('暂无笔记')
            .fontSize(16)
            .fontColor(DunhuangColors.TEXT_LIGHT)
            .margin({ top: 16 })
          Text('点击右上角 + 创建新笔记')
            .fontSize(13)
            .fontColor(DunhuangColors.TEXT_LIGHT)
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.notes, (note: Note) => {
            ListItem() {
              Column() {
                Text(note.title)
                  .fontSize(17)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(DunhuangColors.TEXT_PRIMARY)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')

                Text(note.content)
                  .fontSize(14)
                  .fontColor(DunhuangColors.TEXT_SECONDARY)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
                  .margin({ top: 8 })

                Row() {
                  Text(note.updatedAt.replace('T', ' ').substring(0, 16))
                    .fontSize(12)
                    .fontColor(DunhuangColors.TEXT_LIGHT)
                }
                .width('100%')
                .margin({ top: 10 })
              }
              .width('100%')
              .padding(16)
              .backgroundColor(DunhuangColors.CARD_BG)
              .borderRadius(12)
              .alignItems(HorizontalAlign.Start)
              .onClick(() => {
                router.pushUrl({
                  url: RouterPaths.NOTE_DETAIL,
                  params: { note: note, isEdit: true }
                });
              })
            }
            .padding({ left: 20, right: 20, bottom: 12 })
            .swipeAction({
              end: {
                builder: () => {
                  this.SwipeDeleteButton(note)
                }
              }
            })
          })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DunhuangColors.BACKGROUND)
  }

  @Builder
  SwipeDeleteButton(note: Note) {
    Row() {
      Button('删除')
        .width(80)
        .height('100%')
        .fontSize(14)
        .fontColor(DunhuangColors.WHITE)
        .backgroundColor(DunhuangColors.ERROR)
        .onClick(() => {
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
              action: () => {
                this.deleteNote(note);
              }
            }
          });
        })
    }
    .height('100%')
  }
}
