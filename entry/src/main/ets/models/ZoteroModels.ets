//数据模型定义

//验证请求参数
export interface AuthParams{
  userId:string;
  apiKey:string;
}

//验证响应结果
export interface AuthResponse{
  success:boolean;
  message:string;
  userId?:string;
  username?:string;
}

//文献创建者
export interface Creator{
  name?:string;
  firstName?:string;
  lastName?:string;
  creatorType?:string;
}

//文献数据
export interface ItemData{
  key?:string;
  title?:string;
  itemType?:string;
  creator?:Creator[];
  data?:string;
  abstractNote?:string;
  publicationTitle?:string;
  url?:string;
  parentItem?:string;
}

//文献条目
export interface ZoteroItem{
  key:string;
  version:number;
  deleted?:boolean;
  data:ItemData;
}

//API响应
export interface ApiResponse{
  success:boolean;
  data?:ZoteroItem[];
  error?:string;
  totalResults?:number;
}

//同步状态
export interface SyncStatus{
  isSyncing:boolean;
  lastSyncVersion:number;
  totalItems:number;
  message:string;
}

// 定义凭证类型（或者从 models 导入）
export interface Credentials {
  userId: string;
  apiKey: string;
}













