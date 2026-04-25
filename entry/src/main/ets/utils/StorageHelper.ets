//本地存储工具:持久化存储数据，保存用户配置和同步状态
//导入鸿蒙首选项数据存储模块（用于轻量级键值对存储）
import preferences from '@ohos.data.preferences';
import { Context } from '@kit.AbilityKit';
import { ContextHolder } from './ContextHolder';

const STORAGE_NAME='zotero_data';
const KEY_USER_ID='user_id';
const KEY_API_KEY='api_key';
const KEY_LAST_SYNC_VERSION='last_sync_version';


export class StorageHelper{
  private static prefs:preferences.Preferences|null=null;

    //初始化存储系统
  static async init(context:Context):Promise<void>{
    if(!StorageHelper.prefs){
      StorageHelper.prefs=await preferences.getPreferences(context,STORAGE_NAME);
    }
  }

  //保存用户凭证
  static async saveCredentials(userId:string,apiKey:string):Promise<void>{
    //从全局获取Context
    const context=ContextHolder.getContext();

    if(!StorageHelper.prefs)await StorageHelper.init(context);

    //put方法：将键值对写入Preferences实例中
    await StorageHelper.prefs!.put(KEY_USER_ID,userId);
    await StorageHelper.prefs!.put(KEY_API_KEY,apiKey);

    //将内存中的数据强制刷新到磁盘文件，确保数据持久化，防止应用异常退出导致数据丢失
    await StorageHelper.prefs!.flush();

    console.info('凭证保存成功');
  }

  //获取已保存的用户ID
  static async getUserId():Promise<string>{
    const context = ContextHolder.getContext();

    if(!StorageHelper.prefs)await StorageHelper.init(context);

    const value=await StorageHelper.prefs!.get(KEY_USER_ID,'');

    return value as string;
  }

  //获取已保存的API Key
  static async getApiKey():Promise<string>{
    const context = ContextHolder.getContext();
    if(!StorageHelper.prefs)await StorageHelper.init(context);
    const value=await StorageHelper.prefs!.get(KEY_API_KEY,'');
    return value as string;
  }

  //保存同步版本号
  static async saveSyncVersion(version:number):Promise<void>{
    const context = ContextHolder.getContext();
    if(!StorageHelper.prefs)await StorageHelper.init(context);
    await StorageHelper.prefs!.put(KEY_LAST_SYNC_VERSION,version);
    await StorageHelper.prefs!.flush();//立刻写入磁盘，确保版本号不丢失
  }

  //获取最后一次同步版本号
  static async getSyncVersion():Promise<number>{
    const context = ContextHolder.getContext();
    if(!StorageHelper.prefs)await StorageHelper.init(context);
    //默认值为0，表示没有同步过
    const value=await StorageHelper.prefs!.get(KEY_LAST_SYNC_VERSION,0);
    return value as number;
  }

  //清除所有存储数据
  static async clearAll():Promise<void>{
    const context = ContextHolder.getContext();
    if(!StorageHelper.prefs)await StorageHelper.init(context);
    await StorageHelper.prefs!.clear();
    await StorageHelper.prefs!.flush();
  }
}