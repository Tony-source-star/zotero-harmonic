// entry/src/main/ets/pages/DashboardPage.ets

import { LiteratureItemComponent } from '../component/LiteratureItem';
import { BottomNavBarComponent } from '../component/BottomNavBar';
import {
  LiteratureItemDisplay
} from '../models/ZoteroModels';
import { DataMapper } from '../utils/DataMapper';
import { LiteratureDatabase } from '../database/LiteratureDatabase';
import { ZoteroApiClient } from '../network/ZoteroApiClient';
import { AuthService } from '../services/AuthService';
import { SyncService } from '../sync/SyncService';

@Builder
export function DashboardPageBuilder() {
  DashboardPage();
}

@Component
export struct DashboardPage {
  @Prop navStack: NavPathStack;
  @State displayItems: LiteratureItemDisplay[] = [];
  @State isLoading: boolean = true;
  @State currentTabIndex: number = 0;
  private apiClient: ZoteroApiClient | null = null;

  aboutToAppear() {
    this.initPage();
  }

  async initPage() {
    // 1. 初始化数据库
    const context = getContext(this);
    await LiteratureDatabase.getInstance().init(context);

    // 2. 初始化API客户端
    await this.initApiClient();

    // 3. 加载数据
    await this.loadLiteratureData();
  }

  async initApiClient() {
    const credentials = await AuthService.getInstance().getSavedCredentials();
    if (credentials.userId && credentials.apiKey) {
      this.apiClient = new ZoteroApiClient(credentials.userId, credentials.apiKey);
    }
  }

  async loadLiteratureData() {
    this.isLoading = true;

    try {
      // 1. 先执行增量同步
      const syncResult = await SyncService.getInstance().incrementalSync();
      if (syncResult.success) {
        console.info(syncResult.message);
      }

      // 2. 从本地数据库加载
      let localItems = await LiteratureDatabase.getInstance().getAllLiterature();

      // 3. 转换为UI展示格式
      this.displayItems = DataMapper.mapToDisplayItems(localItems);

    } catch (err) {
      console.error('加载文献数据失败: ' + JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  async syncFromNetwork() {
    if (!this.apiClient) {
      console.info('API客户端未初始化');
      return;
    }

    try {
      const response = await this.apiClient.fetchItems();
      if (response.success && response.data) {
        const literatureItems = DataMapper.mapToLiteratureItems(response.data);
        await LiteratureDatabase.getInstance().insertLiteratureList(literatureItems);
        console.info(`同步成功，共 ${literatureItems.length} 条文献`);
      } else {
        console.error('同步失败: ' + (response.error || '未知错误'));
      }
    } catch (err) {
      console.error('网络同步失败: ' + JSON.stringify(err));
    }
  }

  build() {
    NavDestination() {
      Column() {
        // ========== 顶部导航栏 ==========
        this.TopNavBar()

        // ========== 内容区域 ==========
        if (this.isLoading) {
          this.LoadingView()
        } else if (this.displayItems.length === 0) {
          this.EmptyView()
        } else {
          this.LiteratureList()
        }

        // ========== 底部导航栏 ==========
        BottomNavBarComponent({
          currentIndex: this.currentTabIndex,
          onTabChange: (index: number) => {
            this.currentTabIndex = index;
            if (index === 1) {
              console.info('切换到标签页');
            } else if (index === 2) {
              console.info('切换到个人页');
            } else {
              console.info('切换到文献库');
            }
          }
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
    }
    .hideTitleBar(true)
  }

  @Builder
  TopNavBar() {
    Row() {
      // 返回按钮
      Image($r('app.media.chevron_left'))
        .width(24)
        .height(24)
        .onClick(() => {
          this.navStack.clear();
          this.navStack.pushPathByName('OnboardingPage', null);
        })

      Blank()

      // 标题
      Text('All Items')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)

      Blank()

      // 搜索图标
      Image($r('sys.symbol.magnifyingglass'))
        .width(22)
        .height(22)
        .fillColor('#1A1A1A')
        .onClick(() => {
          console.info('搜索功能待实现');
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  LiteratureList() {
    List() {
      ForEach(this.displayItems, (item: LiteratureItemDisplay, index: number) => {
        ListItem() {
          LiteratureItemComponent({
            item: item,
            onItemClick: () :void=> this.onItemClick(item),
            onDetailClick: ():void => this.onDetailClick(item),
            onLinkClick: ():void => this.onLinkClick(item)
          })
        }
        .margin({ bottom: 1 })
      }, (item: LiteratureItemDisplay, index: number) => item.id)
    }
    .layoutWeight(1)
    .backgroundColor('#F5F5F5')
    .scrollBar(BarState.Auto)
  }

  @Builder
  LoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color('#007AFF')
      Text('加载中...')
        .fontSize(12)
        .fontColor('#666666')
        .margin({ top: 12 })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  EmptyView() {
    Column() {
      Image($r('sys.symbol.folder'))
        .width(60)
        .height(60)
        .fillColor('#999999')
      Text('暂无文献')
        .fontSize(16)
        .fontColor('#999999')
        .margin({ top: 16 })
      Text('请确保网络连接正常')
        .fontSize(12)
        .fontColor('#CCCCCC')
        .margin({ top: 8 })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }

  // ========== 事件处理 ==========
  onItemClick(item: LiteratureItemDisplay) {
    console.info(`点击文献: ${item.title}`);
    // TODO: 打开PDF或链接
  }

  onDetailClick(item: LiteratureItemDisplay) {
    console.info(`查看详情: ${item.title}`);
    // TODO: 跳转到详情页
    // this.navStack.pushPathByName('LiteratureDetailPage', { id: item.id });
  }

  onLinkClick(item: LiteratureItemDisplay) {
    console.info(`打开链接: ${item.title}`);
    // TODO: 打开外部链接
  }
}