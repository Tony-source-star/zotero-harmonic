// entry/src/main/ets/models/ZoteroModels.ets

// ========== 认证相关 ==========
export interface AuthParams {
  userId: string;
  apiKey: string;
}

export interface AuthResponse {
  success: boolean;
  message: string;
  userId?: string;
  username?: string;
}

export interface Credentials {
  userId: string;
  apiKey: string;
}

// ========== 作者/创建者 ==========
// ✅ 修正：creatorType 使用联合类型（字面量）
export type CreatorType = 'author' | 'editor' | 'translator' | 'seriesEditor';

export interface Creator {
  name?: string;              // 机构作者专用
  firstName?: string;         // 个人作者名
  lastName?: string;          // 个人作者姓
  creatorType?: CreatorType;  // 使用精确类型
}

// ========== 标签 ==========
export interface Tag {
  tag: string;
  type?: 0 | 1;  // 0=自动生成, 1=手动添加
}

// ========== 文献库 ==========
export interface Library {
  type: 'user' | 'group';
  id: number;
  name?: string;
}

// ========== 链接 ==========
export interface LinkEntry {
  href: string;
  type: string;
}

// ========== Zotero API 原始数据 ==========
// 基础数据字段（所有文献类型共用）
export interface ItemData {
  // 核心字段
  key?: string;
  version?: number;
  itemType?: string;
  title?: string;
  creators?: Creator[];
  abstractNote?: string;
  tags?: Tag[];
  collections?: string[];
  relations?: Record<string, string>;
  dateAdded?: string;
  dateModified?: string;

  // 通用字段
  url?: string;
  accessDate?: string;
  language?: string;
  rights?: string;
  extra?: string;

  // 期刊文章特有
  publicationTitle?: string;
  journalAbbreviation?: string;
  volume?: string;
  issue?: string;
  pages?: string;
  DOI?: string;
  ISSN?: string;

  // 书籍特有
  publisher?: string;
  place?: string;
  ISBN?: string;
  numPages?: number;

  // 会议论文
  conferenceName?: string;
  conferenceDate?: string;

  // 兼容字段
  parentItem?: string;
  data?: string;  // 某些旧版本 API 可能使用
}

// Zotero API 返回的完整条目
interface GeneratedTypeLiteralInterface_1 {
  creatorSummary?: string;
  numChildren?: number;
  parsedDate?: string;
}

export interface ZoteroItem {
  key: string;
  version: number;
  deleted?: boolean;
  library?: Library;
  links?: Record<string, LinkEntry>;
  meta?: GeneratedTypeLiteralInterface_1;
  data: ItemData;
}

// API 响应封装
export interface ApiResponse {
  success: boolean;
  data?: ZoteroItem[];
  error?: string;
  totalResults?: number;
  lastVersion?: number;        // 新增：服务器返回的最新版本号
  isNotModified?: boolean;     // 新增：304无更新标志
}

// ========== 本地数据库使用的简化类型 ==========
//注意：creators 存的是 JSON 字符串，而不是对象数组
// 这样 @Prop 就可以传递了（因为 string 是简单类型）
export interface LiteratureItem {
  id: string;                    // Zotero key
  title: string;
  itemType: string;
  creatorsJson: string;          // 改为 JSON 字符串，便于 @Prop 传递
  abstractNote: string;
  publicationTitle: string;
  date: string;                  // 发布日期（字符串形式）
  url: string;
  doi: string;
  tagsJson: string;              // 标签也存为 JSON 字符串
  collectionsJson: string;       // 合集 ID 列表存为 JSON 字符串
  version: number;
  dateAdded: number;             // 时间戳
  dateModified: number;          // 时间戳
  syncStatus: SyncStatusEnum;
}

// 同步状态枚举
export enum SyncStatusEnum {
  SYNCED = 0,      // 已同步
  PENDING = 1,     // 待同步
  CONFLICT = 2     // 冲突
}

// UI 层展示用的结构（用于 @Prop 传递）
// 这是给子组件用的，所有字段都是简单类型
export interface LiteratureItemDisplay {
  id: string;
  title: string;
  itemType: string;
  authorsDisplay: string;        // 已格式化的作者字符串，如 "Doe, J et al."
  citationDisplay: string;       // 已格式化的引用字符串
  itemTypeIcon: string;          // 图标名称
  hasUrl: boolean;               // 是否有外部链接
  hasPdf: boolean;               // 是否有 PDF 附件
  publicationTitle: string;
  date: string;
}

// ========== 同步状态 ==========
export interface SyncStatus {
  isSyncing: boolean;
  lastSyncVersion: number;
  totalItems: number;
  message: string;
}