import http from '@ohos.net.http';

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

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('Zotero 文献管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)

        Button('刷新')
          .onClick(() => {
            this.fetchZoteroItems();
          })
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#0078D7')
      .height(56)

      // 加载状态
      if (this.isLoading) {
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

  // 构建子条目行（简化样式）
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

  // 获取条目图标 - 使用 if-else 替代对象字面量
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

  // 获取文件类型（从文件名提取扩展名）
  getFileType(filename: string): string {
    const lastDot = filename.lastIndexOf('.');
    if (lastDot !== -1) {
      return filename.substring(lastDot + 1).toUpperCase();
    }
    return '';
  }

  // 获取文件大小标签 - 使用 if-else 替代对象字面量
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

    // 你的配置
    const userId: string = '20020094';
    const apiKey: string = 'uqoCMr9hPySPnN810nAZXpU6';

    const httpRequest: http.HttpRequest = http.createHttp();
    const url: string = `https://api.zotero.org/users/${userId}/items?format=json&v=3&limit=50`;

    try {
      const response: http.HttpResponse = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Zotero-API-Key': apiKey,
          'Content-Type': 'application/json'
        }
      });

      if (response.responseCode === 200) {
        const result: string = response.result as string;
        this.rawJson = result;

        // 保存原始JSON到控制台，便于调试
        console.info('===== Zotero API 返回数据 =====');
        console.info(result);

        const items: ZoteroItem[] = JSON.parse(result);

        // 解析数据并构建显示结构
        this.buildDisplayStructure(items);

        console.info(`✅ 获取成功，共 ${items.length} 条数据`);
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

  // 构建展示结构（将附件关联到父条目）
  buildDisplayStructure(items: ZoteroItem[]): void {
    // 分离父条目和附件
    const parents: ZoteroItem[] = [];
    const attachments: ZoteroItem[] = [];

    for (const item of items) {
      if (item.data.parentItem) {
        attachments.push(item);
      } else {
        parents.push(item);
      }
    }

    // 构建显示结构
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

      // 查找该父条目的所有附件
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

      // 按key排序 - 使用传统循环替代箭头函数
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