import http from '@ohos.net.http';
import promptAction from '@ohos.promptAction';

// 定义完整的条目类型
interface Creator {
  creatorType: string;
  name: string;
}

interface ZoteroData {
  key: string;
  version: number;
  itemType: string;
  title?: string;
  parentItem?: string;
  creators?: Creator[];
  url?: string;
  accessDate?: string;
  filename?: string;
  linkMode?: string;
  contentType?: string;
  dateAdded?: string;
  dateModified?: string;
}

interface GeneratedTypeLiteralInterface_1 {
  type: string;
  id: number;
  name: string;
}

interface GeneratedTypeLiteralInterface_3 {
  href: string;
}

interface GeneratedTypeLiteralInterface_4 {
  href: string;
}

interface GeneratedTypeLiteralInterface_5 {
  href: string;
}

interface GeneratedTypeLiteralInterface_2 {
  self: GeneratedTypeLiteralInterface_3;
  alternate: GeneratedTypeLiteralInterface_4;
  up?: GeneratedTypeLiteralInterface_5;
}

interface GeneratedTypeLiteralInterface_6 {
  creatorSummary?: string;
  numChildren?: number;
}

interface ZoteroItem {
  key: string;
  version: number;
  library: GeneratedTypeLiteralInterface_1;
  links: GeneratedTypeLiteralInterface_2;
  meta: GeneratedTypeLiteralInterface_6;
  data: ZoteroData;
}

// 用于UI展示的类
class DisplayItem {
  key: string = '';
  title: string = '';
  itemType: string = '';
  isParent: boolean = false;
  parentKey: string = '';
  url: string = '';
  filename: string = '';
  linkMode: string = '';
  contentType: string = '';
  children: DisplayItem[] = [];
  isExpanded: boolean = false;

  constructor() {
  }
}

@Entry
@Component
struct Index {
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  @State displayItems: DisplayItem[] = [];
  @State rawJson: string = '';

  // 输入框状态
  @State userId: string = '';
  @State apiKey: string = '';
  @State showInput: boolean = true;
  @State savedUserId: string = '';
  @State savedApiKey: string = '';

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('Zotero 文献管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)

        if (!this.showInput) {
          Button('设置')
            .onClick(() => {
              this.showInput = true;
              this.displayItems = [];
            })
        }
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#0078D7')
      .height(56)

      // 输入界面
      if (this.showInput) {
        this.buildInputPanel()
      }
      // 加载状态
      else if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#0078D7')
          Text('加载中...')
            .fontSize(14)
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
      // 错误信息
      else if (this.errorMessage !== '') {
        Column() {
          Text('❌ 出错了')
            .fontSize(18)
            .fontColor('#D32F2F')
          Text(this.errorMessage)
            .fontSize(14)
            .margin({ top: 10 })
            .textAlign(TextAlign.Center)
          Button('重新设置')
            .margin({ top: 20 })
            .onClick(() => {
              this.showInput = true;
              this.errorMessage = '';
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding(20)
      }
      // 文献列表
      else {
        List() {
          ForEach(this.displayItems, (item: DisplayItem, index: number) => {
            ListItem() {
              this.buildItemRow(item)
            }
          }, (item: DisplayItem) => item.key)
        }
        .layoutWeight(1)
        .backgroundColor('#F5F5F5')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 构建输入面板
  @Builder
  buildInputPanel() {
    Column() {
      Scroll() {
        Column() {
          // 标题
          Text('Zotero 配置')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 40, bottom: 20 })

          Text('请输入您的 Zotero 账号信息')
            .fontSize(14)
            .fontColor('#666')
            .margin({ bottom: 40 })

          // User ID 输入框
          Text('User ID')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ left: 20, bottom: 5 })

          TextInput({ placeholder: '请输入您的 User ID', text: this.userId })
            .width('90%')
            .height(44)
            .margin({ bottom: 20 })
            .onChange((value: string) => {
              this.userId = value;
            })

          // API Key 输入框
          Text('API Key')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ left: 20, bottom: 5 })

          TextInput({ placeholder: '请输入您的 API Key', text: this.apiKey })
            .width('90%')
            .height(44)
            .type(InputType.Password)
            .margin({ bottom: 30 })
            .onChange((value: string) => {
              this.apiKey = value;
            })

          // 提示信息
          Text('如何获取？')
            .fontSize(12)
            .fontColor('#0078D7')
            .margin({ bottom: 10 })
            .onClick(() => {
              this.showHowToGet();
            })

          Text('1. 访问 zotero.org 并登录\n2. 进入 Settings → Feeds/API\n3. 复制您的 User ID\n4. 点击 "Create new private key" 创建 API Key')
            .fontSize(10)
            .fontColor('#999')
            .margin({ bottom: 30 })
            .textAlign(TextAlign.Start)
            .width('80%')

          // 获取按钮
          Button('获取文献')
            .width('80%')
            .height(48)
            .fontSize(16)
            .backgroundColor('#0078D7')
            .margin({ bottom: 20 })
            .onClick(() => {
              this.saveAndFetch();
            })

          // 测试按钮（使用公开库测试）
          Button('使用测试账号')
            .width('80%')
            .height(48)
            .fontSize(16)
            .backgroundColor('#4CAF50')
            .onClick(() => {
              this.userId = '475425';  // Z public library
              this.apiKey = '';         // 公开库不需要 API Key
              this.saveAndFetch();
            })
        }
        .width('100%')
        .padding(20)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('white')
  }

  // 保存并获取文献
  async saveAndFetch(): Promise<void> {
    // 验证输入
    if (!this.userId || this.userId.trim() === '') {
      promptAction.showToast({
        message: '请输入 User ID',
        duration: 2000
      });
      return;
    }

    // 保存配置
    this.savedUserId = this.userId.trim();
    this.savedApiKey = this.apiKey.trim();

    // 切换到文献列表视图
    this.showInput = false;

    // 获取文献
    await this.fetchZoteroItems();
  }

  // 显示帮助信息
  showHowToGet(): void {
    promptAction.showToast({
      message: '请访问 zotero.org/settings/keys 获取',
      duration: 3000
    });
  }

  // 构建单个条目行
  @Builder
  buildItemRow(item: DisplayItem) {
    Column() {
      // 主条目行
      Row() {
        // 展开/收起图标（仅父条目显示）
        if (item.isParent && item.children.length > 0) {
          Text(item.isExpanded ? '▼' : '▶')
            .fontSize(12)
            .margin({ right: 8 })
            .onClick(() => {
              item.isExpanded = !item.isExpanded;
              this.displayItems = [...this.displayItems];
            })
        } else {
          Blank().width(24)
        }

        // 类型图标
        Text(this.getItemIcon(item.itemType))
          .fontSize(18)
          .margin({ right: 8 })

        // 标题
        Column() {
          Text(item.title.length > 50 ?
            item.title.substring(0, 50) + '...' : item.title)
            .fontSize(14)
            .fontWeight(item.isParent ? FontWeight.Medium : FontWeight.Normal)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)

          // 显示类型标签
          Text(this.getItemTypeLabel(item))
            .fontSize(10)
            .fontColor('#666')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        // 文件信息（仅附件显示）
        if (!item.isParent && item.filename) {
          Text(this.getFileSizeLabel(item.filename))
            .fontSize(10)
            .fontColor('#0078D7')
            .margin({ right: 8 })
        }
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)
      .margin({ bottom: 4 })
      .onClick(() => {
        // 点击跳转到详情页（如果有URL）
        if (item.url) {
          console.info('打开链接: ' + item.url);
          promptAction.showToast({
            message: '链接: ' + item.url,
            duration: 2000
          });
        }
      })

      // 子条目列表（仅当展开时显示）
      if (item.isExpanded && item.children.length > 0) {
        Column() {
          ForEach(item.children, (child: DisplayItem, childIndex: number) => {
            this.buildChildRow(child)
          }, (child: DisplayItem) => child.key)
        }
        .margin({ left: 28, bottom: 4 })
      }
    }
    .margin({ left: 12, right: 12, top: 4 })
  }

  // 构建子条目行
  @Builder
  buildChildRow(child: DisplayItem) {
    Row() {
      Text('📎')
        .fontSize(14)
        .margin({ right: 8 })

      Text(child.title)
        .fontSize(12)
        .fontColor('#666')
        .layoutWeight(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .maxLines(1)

      if (child.filename) {
        Text(this.getFileType(child.filename))
          .fontSize(10)
          .fontColor('#4CAF50')
          .margin({ right: 8 })
      }
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#FAFAFA')
    .borderRadius(6)
    .margin({ bottom: 2 })
  }

  // 获取条目图标
  getItemIcon(itemType: string): string {
    if (itemType === 'blogPost') {
      return '📝';
    } else if (itemType === 'attachment') {
      return '📎';
    } else if (itemType === 'book') {
      return '📚';
    } else if (itemType === 'journalArticle') {
      return '📄';
    } else if (itemType === 'conferencePaper') {
      return '🎤';
    } else if (itemType === 'thesis') {
      return '📖';
    } else {
      return '📄';
    }
  }

  // 获取条目类型标签
  getItemTypeLabel(item: DisplayItem): string {
    if (item.isParent) {
      return '文献条目';
    }
    if (item.contentType === 'application/pdf') {
      return 'PDF文档';
    }
    if (item.linkMode === 'imported_url') {
      return '网页快照';
    }
    return '附件';
  }

  // 获取文件类型
  getFileType(filename: string): string {
    const lastDot = filename.lastIndexOf('.');
    if (lastDot !== -1) {
      return filename.substring(lastDot + 1).toUpperCase();
    }
    return '';
  }

  // 获取文件大小标签
  getFileSizeLabel(filename: string): string {
    const ext = this.getFileType(filename);
    if (ext === 'PDF') {
      return '📄 PDF';
    } else if (ext === 'HTML') {
      return '🌐 HTML';
    } else {
      return '📎';
    }
  }

  // 获取Zotero文献
  async fetchZoteroItems(): Promise<void> {
    this.isLoading = true;
    this.errorMessage = '';

    const httpRequest: http.HttpRequest = http.createHttp();
    let url: string = `https://api.zotero.org/users/${this.savedUserId}/items?format=json&v=3&limit=50`;

    // 构建请求头
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };

    // 如果有 API Key，则添加到请求头
    if (this.savedApiKey && this.savedApiKey !== '') {
      headers['Zotero-API-Key'] = this.savedApiKey;
    }

    try {
      const response: http.HttpResponse = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: headers
      });

      if (response.responseCode === 200) {
        const result: string = response.result as string;
        this.rawJson = result;

        console.info('===== Zotero API 返回数据 =====');
        console.info(result);

        const items: ZoteroItem[] = JSON.parse(result);

        if (items.length === 0) {
          this.errorMessage = '没有找到文献，请检查您的账号是否有文献';
        } else {
          this.buildDisplayStructure(items);
          promptAction.showToast({
            message: `✅ 获取成功，共 ${items.length} 条数据`,
            duration: 2000
          });
        }
      } else if (response.responseCode === 403) {
        this.errorMessage = 'API Key 无效或没有权限访问该库';
      } else if (response.responseCode === 404) {
        this.errorMessage = '用户不存在，请检查 User ID';
      } else {
        this.errorMessage = `请求失败: ${response.responseCode}`;
        console.error('请求失败: ' + response.responseCode);
      }
    } catch (err) {
      const error: Error = err as Error;
      this.errorMessage = `网络请求出错: ${error.message}`;
      console.error('请求失败: ' + error.message);
    } finally {
      this.isLoading = false;
      httpRequest.destroy();
    }
  }

  // 构建展示结构
  buildDisplayStructure(items: ZoteroItem[]): void {
    const parents: ZoteroItem[] = [];
    const attachments: ZoteroItem[] = [];

    for (const item of items) {
      if (item.data.parentItem) {
        attachments.push(item);
      } else {
        parents.push(item);
      }
    }

    const displayItems: DisplayItem[] = [];

    for (const parent of parents) {
      const parentDisplay = new DisplayItem();
      parentDisplay.key = parent.key;
      parentDisplay.title = parent.data.title || '无标题';
      parentDisplay.itemType = parent.data.itemType;
      parentDisplay.isParent = true;
      parentDisplay.url = parent.data.url || '';
      parentDisplay.children = [];
      parentDisplay.isExpanded = false;

      for (const attachment of attachments) {
        if (attachment.data.parentItem === parent.key) {
          const childDisplay = new DisplayItem();
          childDisplay.key = attachment.key;
          childDisplay.title = attachment.data.title || '附件';
          childDisplay.itemType = attachment.data.itemType;
          childDisplay.isParent = false;
          childDisplay.parentKey = parent.key;
          childDisplay.url = attachment.data.url || '';
          childDisplay.filename = attachment.data.filename || '';
          childDisplay.linkMode = attachment.data.linkMode || '';
          childDisplay.contentType = attachment.data.contentType || '';
          childDisplay.children = [];
          childDisplay.isExpanded = false;

          parentDisplay.children.push(childDisplay);
        }
      }

      parentDisplay.children.sort((a: DisplayItem, b: DisplayItem) => {
        if (a.key < b.key) {
          return -1;
        } else if (a.key > b.key) {
          return 1;
        } else {
          return 0;
        }
      });

      displayItems.push(parentDisplay);
    }

    this.displayItems = displayItems;
    console.info(`📊 解析完成: ${displayItems.length} 个文献条目, 总计 ${attachments.length} 个附件`);
  }
}