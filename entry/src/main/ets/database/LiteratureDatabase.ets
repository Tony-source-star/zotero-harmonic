// entry/src/main/ets/database/LiteratureDatabase.ets

import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { LiteratureItem, SyncStatusEnum } from '../models/ZoteroModels';

/**
 * 文献数据库管理类
 */
export class LiteratureDatabase {
  private static instance: LiteratureDatabase;
  private store?: relationalStore.RdbStore;
  private isInitialized: boolean = false;

  private constructor() {}

  static getInstance(): LiteratureDatabase {
    if (!LiteratureDatabase.instance) {
      LiteratureDatabase.instance = new LiteratureDatabase();
    }
    return LiteratureDatabase.instance;
  }

  /**
   * 初始化数据库
   */
  async init(context: Context): Promise<void> {
    if (this.isInitialized) {
      return;
    }

    try {
      const config: relationalStore.StoreConfig = {
        name: 'zotero.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };

      this.store = await relationalStore.getRdbStore(context, config);
      await this.createTable();

      this.isInitialized = true;
      console.info('数据库初始化成功');
    } catch (err) {
      const error = err as BusinessError;
      console.error(`数据库初始化失败: ${error.message}`);
    }
  }

  /**
   * 创建文献表
   */
  private async createTable(): Promise<void> {
    const sql = `
      CREATE TABLE IF NOT EXISTS literature (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        itemType TEXT NOT NULL,
        creatorsJson TEXT NOT NULL,
        abstractNote TEXT,
        publicationTitle TEXT,
        date TEXT,
        url TEXT,
        doi TEXT,
        tagsJson TEXT,
        collectionsJson TEXT,
        version INTEGER,
        dateAdded INTEGER,
        dateModified INTEGER,
        syncStatus INTEGER DEFAULT 0
      )
    `;

    try {
      await this.store!.executeSql(sql);
      console.info('数据表创建成功');
    } catch (err) {
      const error = err as BusinessError;
      console.error(`数据表创建失败: ${error.message}`);
    }
  }

  /**
   * 插入或更新单条文献
   */
  async insertOrUpdate(item: LiteratureItem): Promise<void> {
    if (!this.store) {
      console.error('数据库未初始化');
      return;
    }

    const valueBucket: relationalStore.ValuesBucket = {
      'id': item.id,
      'title': item.title,
      'itemType': item.itemType,
      'creatorsJson': item.creatorsJson,
      'abstractNote': item.abstractNote || '',
      'publicationTitle': item.publicationTitle || '',
      'date': item.date || '',
      'url': item.url || '',
      'doi': item.doi || '',
      'tagsJson': item.tagsJson || '[]',
      'collectionsJson': item.collectionsJson || '[]',
      'version': item.version,
      'dateAdded': item.dateAdded,
      'dateModified': item.dateModified,
      'syncStatus': item.syncStatus
    };

    try {
      // ✅ 修复：使用 RdbPredicates 对象
      const predicates = new relationalStore.RdbPredicates('literature');
      predicates.equalTo('id', item.id);
      await this.store!.delete(predicates);

      // 插入新记录
      await this.store!.insert('literature', valueBucket);
    } catch (err) {
      const error = err as BusinessError;
      console.error(`插入/更新文献失败 ${item.id}: ${error.message}`);
    }
  }

  /**
   * 批量插入文献列表
   */
  async insertLiteratureList(items: LiteratureItem[]): Promise<void> {
    if (!this.store) {
      console.error('数据库未初始化');
      return;
    }

    if (items.length === 0) {
      return;
    }

    try {
      await this.store!.beginTransaction();

      for (const item of items) {
        await this.insertOrUpdate(item);
      }

      await this.store!.commit();
      console.info(`批量插入成功，共 ${items.length} 条文献`);
    } catch (err) {
      await this.store!.rollBack();
      const error = err as BusinessError;
      console.error(`批量插入失败: ${error.message}`);
    }
  }

  /**
   * 获取所有文献
   */
  async getAllLiterature(): Promise<LiteratureItem[]> {
    if (!this.store) {
      console.error('数据库未初始化');
      return [];
    }

    const items: LiteratureItem[] = [];

    try {
      const predicates = new relationalStore.RdbPredicates('literature');
      predicates.orderByDesc('dateAdded');

      const resultSet = await this.store!.query(predicates);

      while (resultSet.goToNextRow()) {
        const item = this.parseResultSet(resultSet);
        items.push(item);
      }

      resultSet.close();
      console.info(`查询文献成功，共 ${items.length} 条`);
    } catch (err) {
      const error = err as BusinessError;
      console.error(`查询文献失败: ${error.message}`);
    }

    return items;
  }

  /**
   * 根据ID获取单条文献
   */
  async getLiteratureById(id: string): Promise<LiteratureItem | null> {
    if (!this.store) {
      console.error('数据库未初始化');
      return null;
    }

    try {
      const predicates = new relationalStore.RdbPredicates('literature');
      predicates.equalTo('id', id);

      const resultSet = await this.store!.query(predicates);

      if (resultSet.goToFirstRow()) {
        const item = this.parseResultSet(resultSet);
        resultSet.close();
        return item;
      }

      resultSet.close();
      return null;
    } catch (err) {
      const error = err as BusinessError;
      console.error(`查询文献失败 ID ${id}: ${error.message}`);
      return null;
    }
  }

  /**
   * 根据合集ID获取文献列表
   */
  async getLiteratureByCollection(collectionId: string): Promise<LiteratureItem[]> {
    if (!this.store) {
      console.error('数据库未初始化');
      return [];
    }

    const items: LiteratureItem[] = [];

    try {
      // 使用 like 查询
      const predicates = new relationalStore.RdbPredicates('literature');
      predicates.like('collectionsJson', `%${collectionId}%`);
      predicates.orderByDesc('dateAdded');

      const resultSet = await this.store!.query(predicates);

      while (resultSet.goToNextRow()) {
        const item = this.parseResultSet(resultSet);
        items.push(item);
      }

      resultSet.close();
    } catch (err) {
      const error = err as BusinessError;
      console.error(`按合集查询失败: ${error.message}`);
    }

    return items;
  }

  /**
   * 搜索文献
   */
  async searchLiterature(keyword: string): Promise<LiteratureItem[]> {
    if (!this.store) {
      console.error('数据库未初始化');
      return [];
    }

    const items: LiteratureItem[] = [];

    try {
      const predicates = new relationalStore.RdbPredicates('literature');
      predicates.like('title', `%${keyword}%`)
        .or()
        .like('creatorsJson', `%${keyword}%`);
      predicates.orderByDesc('dateAdded');

      const resultSet = await this.store!.query(predicates);

      while (resultSet.goToNextRow()) {
        const item = this.parseResultSet(resultSet);
        items.push(item);
      }

      resultSet.close();
    } catch (err) {
      const error = err as BusinessError;
      console.error(`搜索失败: ${error.message}`);
    }

    return items;
  }

  /**
   * 删除单条文献
   */
  async deleteLiterature(id: string): Promise<void> {
    if (!this.store) {
      console.error('数据库未初始化');
      return;
    }

    try {
      // ✅ 修复：使用 RdbPredicates 对象
      const predicates = new relationalStore.RdbPredicates('literature');
      predicates.equalTo('id', id);
      await this.store!.delete(predicates);
      console.info(`删除文献成功: ${id}`);
    } catch (err) {
      const error = err as BusinessError;
      console.error(`删除文献失败: ${error.message}`);
    }
  }

  /**
   * 清空所有文献
   */
  async clearAll(): Promise<void> {
    if (!this.store) {
      console.error('数据库未初始化');
      return;
    }

    try {
      // ✅ 修复：使用 RdbPredicates 对象
      const predicates = new relationalStore.RdbPredicates('literature');
      await this.store!.delete(predicates);
      console.info('清空所有文献成功');
    } catch (err) {
      const error = err as BusinessError;
      console.error(`清空文献失败: ${error.message}`);
    }
  }

  /**
   * 获取文献总数
   */
  async getCount(): Promise<number> {
    if (!this.store) {
      return 0;
    }

    try {
      const predicates = new relationalStore.RdbPredicates('literature');
      const resultSet = await this.store!.query(predicates);
      let count = 0;
      while (resultSet.goToNextRow()) {
        count++;
      }
      resultSet.close();
      return count;
    } catch (err) {
      const error = err as BusinessError;
      console.error(`获取数量失败: ${error.message}`);
      return 0;
    }
  }

  /**
   * 解析查询结果集
   */
  private parseResultSet(resultSet: relationalStore.ResultSet): LiteratureItem {
    return {
      id: resultSet.getString(resultSet.getColumnIndex('id')),
      title: resultSet.getString(resultSet.getColumnIndex('title')),
      itemType: resultSet.getString(resultSet.getColumnIndex('itemType')),
      creatorsJson: resultSet.getString(resultSet.getColumnIndex('creatorsJson')),
      abstractNote: resultSet.getString(resultSet.getColumnIndex('abstractNote')),
      publicationTitle: resultSet.getString(resultSet.getColumnIndex('publicationTitle')),
      date: resultSet.getString(resultSet.getColumnIndex('date')),
      url: resultSet.getString(resultSet.getColumnIndex('url')),
      doi: resultSet.getString(resultSet.getColumnIndex('doi')),
      tagsJson: resultSet.getString(resultSet.getColumnIndex('tagsJson')),
      collectionsJson: resultSet.getString(resultSet.getColumnIndex('collectionsJson')),
      version: resultSet.getLong(resultSet.getColumnIndex('version')),
      dateAdded: resultSet.getLong(resultSet.getColumnIndex('dateAdded')),
      dateModified: resultSet.getLong(resultSet.getColumnIndex('dateModified')),
      syncStatus: resultSet.getLong(resultSet.getColumnIndex('syncStatus')) as SyncStatusEnum
    };
  }

  /**
   * 关闭数据库
   */
  async close(): Promise<void> {
    if (this.store) {
      await this.store.close();
      this.isInitialized = false;
      console.info('数据库已关闭');
    }
  }
}