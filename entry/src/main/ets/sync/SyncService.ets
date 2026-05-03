// entry/src/main/ets/sync/SyncService.ets

import { ZoteroApiClient } from '../network/ZoteroApiClient';
import { StorageHelper } from '../utils/StorageHelper';
import { DataMapper } from '../utils/DataMapper';
import { LiteratureDatabase } from '../database/LiteratureDatabase';

interface GeneratedTypeLiteralInterface_1 {
  success: boolean;
  added: number;
  message: string;
}

interface GeneratedTypeLiteralInterface_2 {
  success: boolean;
  added: number;
  message: string;
}

export class SyncService {
  private static instance: SyncService;
  private apiClient: ZoteroApiClient | null = null;

  static getInstance(): SyncService {
    if (!SyncService.instance) {
      SyncService.instance = new SyncService();
    }
    return SyncService.instance;
  }

  async init() {
    const userId = await StorageHelper.getUserId();
    const apiKey = await StorageHelper.getApiKey();
    if (userId && apiKey) {
      this.apiClient = new ZoteroApiClient(userId, apiKey);
    }
  }

  /**
   * 增量同步
   * 流程：
   * 1. 获取本地版本号（since）
   * 2. 请求服务器，只获取 version > since 的数据
   * 3. 更新本地数据库
   * 4. 保存新的版本号
   */
  async incrementalSync(): Promise<GeneratedTypeLiteralInterface_1> {
    if (!this.apiClient) {
      await this.init();
      if (!this.apiClient) {
        return { success: false, added: 0, message: 'API客户端未初始化' };
      }
    }

    try {
      // 1. 获取本地保存的版本号
      const localVersion = await StorageHelper.getSyncVersion();
      console.info(`本地版本号: ${localVersion}`);

      // 2. 请求服务器（携带 since 参数）
      const response = await this.apiClient!.fetchItems(localVersion);

      // 3. 处理304无更新
      if (response.isNotModified) {
        console.info('没有新数据需要同步');
        return { success: true, added: 0, message: '已是最新' };
      }

      if (!response.success || !response.data) {
        return { success: false, added: 0, message: response.error || '同步失败' };
      }

      // 4. 转换并存入数据库
      const literatureItems = DataMapper.mapToLiteratureItems(response.data);
      await LiteratureDatabase.getInstance().insertLiteratureList(literatureItems);
      console.info(`同步了 ${literatureItems.length} 条文献`);

      // 5. 保存新的版本号（使用服务器返回的版本号）
      if (response.lastVersion) {
        await StorageHelper.saveSyncVersion(response.lastVersion);
        console.info(`版本号已更新: ${localVersion} → ${response.lastVersion}`);
      }

      return {
        success: true,
        added: literatureItems.length,
        message: `同步成功，更新了 ${literatureItems.length} 条文献`
      };

    } catch (err) {
      console.error(`增量同步失败: ${JSON.stringify(err)}`);
      return { success: false, added: 0, message: `同步失败: ${err}` };
    }
  }

  /**
   * 全量同步（首次使用，since=0）
   */
  async fullSync(): Promise<GeneratedTypeLiteralInterface_2> {
    // since=0 表示从最开始拉取
    return this.incrementalSync();
  }
}