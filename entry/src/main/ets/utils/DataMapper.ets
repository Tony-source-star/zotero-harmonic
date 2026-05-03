// entry/src/main/ets/mappers/DataMapper.ets
/**
 * 数据映射器类
 * 作用：将不同层级的数据格式互相转换
 * 数据流向：
 * API返回(JSON) → 本地数据库(LiteratureItem) → UI展示(LiteratureItemDisplay)
 *      ↑                    ↑                          ↑
 *  ZoteroItem       存到数据库的格式            界面直接使用的格式
 */

import {
  ZoteroItem,
  LiteratureItem,
  LiteratureItemDisplay,
  SyncStatusEnum,
  Creator,
  Tag
} from '../models/ZoteroModels';

export class DataMapper {

  /**
   * API 条目 → 本地数据库条目:将单个API条目转换为本地数据库条目
   */
  static mapToLiteratureItem(apiItem: ZoteroItem): LiteratureItem {
    const data = apiItem.data;

    return {
      id: apiItem.key,
      title: data.title || 'Untitled',
      itemType: data.itemType || 'document',
      creatorsJson: JSON.stringify(data.creators || []),
      abstractNote: data.abstractNote || '',
      publicationTitle: data.publicationTitle || '',
      date: data.dateAdded ? data.dateAdded.substring(0, 10) : '',
      url: data.url || '',
      doi: data.DOI || '',
      tagsJson: JSON.stringify((data.tags || []).map(t => t.tag)),
      collectionsJson: JSON.stringify(data.collections || []),
      //版本号：用于增量同步，判断哪些数据更新了
      version: apiItem.version,
      dateAdded: DataMapper.parseZoteroDate(data.dateAdded),
      dateModified: DataMapper.parseZoteroDate(data.dateModified),
      syncStatus: SyncStatusEnum.SYNCED
    };
  }

  /**
   * 本地数据库条目 → UI 展示条目
   * 使用类名调用静态方法
   */
  static mapToDisplayItem(item: LiteratureItem): LiteratureItemDisplay {
    const creators = JSON.parse(item.creatorsJson) as Creator[];
    const tags = JSON.parse(item.tagsJson) as string[];

    return {
      id: item.id,
      title: item.title,
      itemType: item.itemType,
      authorsDisplay: DataMapper.formatAuthors(creators),
      //生成引用字符串：用于在列表中显示简要引用信息
      citationDisplay: DataMapper.formatCitation(item, creators),
      //根据文献类型确定图标名称
      itemTypeIcon: DataMapper.getItemTypeIcon(item.itemType),
      //是否有关联网页
      hasUrl: item.url !== '' || item.doi !== '',
      //是否有PDF附件 todo:目前固定false，后续会从API数据判断
      hasPdf: false,
      publicationTitle: item.publicationTitle,
      date: item.date
    };
  }

  /**
   * 批量转换
   */
  static mapToDisplayItems(items: LiteratureItem[]): LiteratureItemDisplay[] {
    return items.map(item => DataMapper.mapToDisplayItem(item));
  }

  // ========== 私有静态方法 ==========

  private static parseZoteroDate(dateStr?: string): number {
    if (!dateStr) return Date.now();
    return new Date(dateStr).getTime();
  }

  private static formatAuthors(creators: Creator[]): string {
    if (!creators || creators.length === 0) return '';

    const authors = creators
      .filter(c => c.creatorType === 'author')
      .map(c => c.name ? c.name : `${c.lastName || ''}, ${c.firstName || ''}`.trim())
      .filter(name => name !== ',' && name !== '');

    if (authors.length === 0) return '';
    if (authors.length === 1) return authors[0];
    if (authors.length === 2) return `${authors[0]} and ${authors[1]}`;
    return `${authors[0]} et al.`;
  }

  private static formatCitation(item: LiteratureItem, creators: Creator[]): string {
    const authors = DataMapper.formatAuthors(creators);
    const year = item.date ? item.date.substring(0, 4) : 'n.d.';
    const title = item.title.length > 50 ? item.title.substring(0, 47) + '...' : item.title;

    let citation = '';
    if (authors) citation += authors;
    if (authors && year) citation += ` (${year})`;
    else if (year) citation += `(${year})`;
    if (title) citation += ` ${title}`;
    if (item.publicationTitle) citation += `. ${item.publicationTitle}`;

    return citation || item.title || 'Untitled';
  }

  private static getItemTypeIcon(itemType: string): string {
    const iconMap: Record<string, string> = {
      'journalArticle': 'newspaper',
      'book': 'book',
      'bookSection': 'chapter',
      'conferencePaper': 'person_2',
      'thesis': 'graduationcap',
      'report': 'document',
      'webpage': 'globe',
      'note': 'note',
      'attachment': 'paperclip'
    };
    return iconMap[itemType] || 'document';
  }

  static mapToLiteratureItems(apiItems: ZoteroItem[]): LiteratureItem[] {
    const items: LiteratureItem[] = [];
    for (const item of apiItems) {
      items.push(DataMapper.mapToLiteratureItem(item));  // ✅ 使用类名
    }
    return items;
  }
}