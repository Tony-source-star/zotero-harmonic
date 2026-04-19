import http from '@ohos.net.http';
import preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';

// 定义 Creator 接口
interface Creator {
  name?: string;
  firstName?: string;
  lastName?: string;
}

// 定义 ItemData 接口
interface ItemData {
  title?: string;
  itemType?: string;
  creators?: Creator[];
  date?: string;
  parentItem?: string;
}

// 定义 ZoteroItem 接口
interface ZoteroItem {
  key: string;
  version: number; deleted?: boolean;
  data: ItemData;
}

// 定义请求响应接口
interface RequestResponse {
  items: ZoteroItem[];
}

@Entry
@Component
struct Index {
  @State userId: string = '';
  @State apiKey: string = '';
  @State isLoading: boolean = false;
  @State syncStatus: string = '';
  @State itemsList: string[] = [];

  build() {
    Column() {
      // 输入区域
      TextInput({ placeholder: 'User ID' })
        .onChange((val: string) => {
          this.userId = val;
        })
      TextInput({ placeholder: 'API Key' })
        .onChange((val: string) => {
          this.apiKey = val;
        })

      // 状态显示
      Text(this.syncStatus)
        .fontSize(12)
        .fontColor('#666')
        .margin(10)

      // 按钮区域
      Row() {
        Button('首次同步（全量）')
          .onClick(() => {
            this.fullSync();
          })
        Button('增量同步')
          .onClick(() => {
            this.incrementalSync();
          })
      }
      .margin(10)

      // 文献列表
      if (this.isLoading) {
        LoadingProgress()
      } else {
        List() {
          ForEach(this.itemsList, (title: string, index: number) => {
            ListItem() {
              Text(title).padding(10)
            }
          }, (title: string, index: number) => {
            return title + index;
          })
        }
      }
    }
    .padding(20)
  }

  // ========== 核心同步逻辑 ==========

  /**
   * 获取存储的版本号
   */
  async getLastVersion(): Promise<number> {
    try {
      const prefs = await preferences.getPreferences(getContext(this), 'zotero_sync');
      const version = await prefs.get('lastSyncVersion', 0);
      console.info('读取本地版本号: ' + version);
      return version as number;
    } catch (err) {
      console.error('读取版本号失败: ' + JSON.stringify(err));
      return 0;
    }
  }

  /**
   * 保存版本号（保存这批数据中的最大版本号）
   */
  async saveLastVersion(version: number): Promise<void> {
    try {
      const prefs = await preferences.getPreferences(getContext(this), 'zotero_sync');
      await prefs.put('lastSyncVersion', version);
      await prefs.flush();
      console.info('保存版本号: ' + version);
    } catch (err) {
      console.error('保存版本号失败: ' + JSON.stringify(err));
    }
  }

  /**
   * 通用请求方法
   */
  async requestItems(url: string): Promise<RequestResponse> {
    const httpRequest = http.createHttp();
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };
    if (this.apiKey !== '') {
      headers['Zotero-API-Key'] = this.apiKey;
    }

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: headers
      });

      if (response.responseCode === 200) {
        const resultStr = response.result as string;
        const items = JSON.parse(resultStr) as ZoteroItem[];
        console.info('请求成功，返回 ' + items.length + ' 条数据');
        const res: RequestResponse = {
          items: items
        };
        return res;
      } else {
        console.error('请求失败，状态码: ' + response.responseCode);
        const errRes: RequestResponse = {
          items: []
        };
        return errRes;
      }
    } catch (err) {
      console.error('请求异常: ' + JSON.stringify(err));
      const errRes: RequestResponse = {
        items: []
      };
      return errRes;
    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 处理数据：提取标题、记录最大版本号
   */
  async processItemsData(items: ZoteroItem[]): Promise<void> {
    const newTitles: string[] = [];
    let maxVersion = 0;

    for (let i = 0; i < items.length; i++) {
      const item = items[i];

      // 记录最大版本号
      if (item.version > maxVersion) {
        maxVersion = item.version;
      }

      // 处理删除（deleted 字段标记）
      if (item.deleted === true) {
        console.info('删除文献: ' + item.key);
      } else {
        // 获取标题
        let title = '无标题';
        if (item.data && item.data.title && item.data.title !== '') {
          title = item.data.title;
        }
        newTitles.push(title + ' (v' + item.version + ')');
        console.info('同步文献: ' + title + ', 版本: ' + item.version);
      }
    }

    // 更新显示列表
    this.itemsList = newTitles;

    // 保存最大版本号
    if (maxVersion > 0) {
      await this.saveLastVersion(maxVersion);
    }

    this.syncStatus = '处理完成，共 ' + items.length + ' 条数据，最新版本: ' + maxVersion;
    promptAction.showToast({
      message: '处理完成，共 ' + items.length + ' 条数据'
    });
  }

  /**
   * 全量同步（首次同步使用）
   */
  async fullSync(): Promise<void> {
    if (this.userId === '') {
      promptAction.showToast({
        message: '请输入 User ID'
      });
      return;
    }

    this.isLoading = true;
    this.syncStatus = '全量同步中...';

    try {
      const url = 'https://api.zotero.org/users/' + this.userId + '/items?format=json&v=3&limit=100';
      console.info('全量请求URL: ' + url);

      const res = await this.requestItems(url);
      const items = res.items;

      if (items.length === 0) {
        this.syncStatus = '没有找到文献';
        promptAction.showToast({ message: '没有找到文献' });
      } else {
        await this.processItemsData(items);
        this.syncStatus = '全量同步完成，共 ' + items.length + ' 条文献';
      }
    } catch (err) {
      const error = err as Error;
      this.syncStatus = '同步失败: ' + error.message;
      promptAction.showToast({
        message: '同步失败: ' + error.message
      });
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 增量同步（核心功能）
   */
  async incrementalSync(): Promise<void> {
    if (this.userId === '') {
      promptAction.showToast({
        message: '请输入 User ID'
      });
      return;
    }

    this.isLoading = true;
    this.syncStatus = '增量同步中...';

    try {
      // 1. 获取上次同步的版本号
      const lastVersion = await this.getLastVersion();
      console.info('上次同步版本: ' + lastVersion);

      // 2. 请求增量数据（带上 since 参数）
      const url = 'https://api.zotero.org/users/' + this.userId + '/items?since=' + lastVersion + '&format=json&v=3';
      console.info('增量请求URL: ' + url);

      const res = await this.requestItems(url);
      const items = res.items;

      console.info('增量数据条数: ' + items.length);

      // 3. 如果没有新数据
      if (items.length === 0) {
        this.syncStatus = '已是最新，当前版本: ' + lastVersion;
        promptAction.showToast({
          message: '已是最新数据'
        });
        this.isLoading = false;
        return;
      }

      // 4. 处理增量数据
      await this.processItemsData(items);

      // 5. 获取新保存的版本号
      const newVersion = await this.getLastVersion();
      this.syncStatus = '增量同步完成，版本: ' + lastVersion + ' → ' + newVersion;

    } catch (err) {
      const error = err as Error;
      this.syncStatus = '同步失败: ' + error.message;
      promptAction.showToast({
        message: '同步失败: ' + error.message
      });
    } finally {
      this.isLoading = false;
    }
  }
}