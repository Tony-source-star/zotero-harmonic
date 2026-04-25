import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { BusinessError } from '@ohos.base';
import preferences from '@ohos.data.preferences';  // 新增：用于存储配置
import {ContextHolder}from '../utils/ContextHolder';
import { StorageHelper } from '../utils/StorageHelper';

export default class EntryAbility extends UIAbility {
  // 新增：存储应用配置
  private appPreferences?: preferences.Preferences;

  async onCreate(want: Object, launchParam: Object): Promise<void> {
    console.info('Zotero EntryAbility onCreate');

    ContextHolder.setContext(this.context);
    console.info('ContextHolder 初始化成功');

    // 使用刚刚设置的 Context 初始化 StorageHelper
    await StorageHelper.init(this.context);
    console.info('StorageHelper 初始化成功');

    // TODO:1. 初始化数据库连接
    await this.initDatabase();

    // 2. 加载用户配置
    this.appPreferences = await preferences.getPreferences(this.context, 'zotero_config');

    // TODO:3. 检查是否需要数据迁移
    await this.checkMigration();

    // TODO:4. 初始化网络请求配置
    await this.initHttpClient();
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    console.info('Zotero EntryAbility onWindowStageCreate');

    // 设置窗口为全屏（沉浸式效果）
    windowStage.getMainWindow().then(mainWindow => {
      mainWindow.setWindowLayoutFullScreen(true);
      mainWindow.setWindowSystemBarEnable(['status', 'navigation']);
    });

    // 加载 RootPage（使用 Navigation 架构）
    windowStage.loadContent('pages/RootPage', (err: BusinessError) => {
      if (err.code) {
        console.error('Failed to load content: ' + JSON.stringify(err));
        return;
      }
      console.info('Succeeded in loading the content.');
    });
  }

  onForeground(): void {
    console.info('Zotero EntryAbility onForeground');
    // 应用回到前台时，可以刷新文献列表
    // 或者同步云端数据
  }

  onBackground(): void {
    console.info('Zotero EntryAbility onBackground');
    // 应用退到后台时，可以保存当前状态
    // 暂停网络请求等
  }

  // 以下是对应的初始化方法
  private async initDatabase(): Promise<void> {
    console.info('Initializing database...');
    // TODO: 初始化 Zotero 数据库
  }

  private async checkMigration(): Promise<void> {
    console.info('Checking data migration...');
    // TODO: 检查是否需要数据迁移
  }

  private async initHttpClient(): Promise<void> {
    console.info('Initializing HTTP client...');
    // TODO: 初始化网络请求库
  }
}