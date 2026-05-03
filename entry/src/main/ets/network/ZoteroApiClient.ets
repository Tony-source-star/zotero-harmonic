import http from '@ohos.net.http';
import {ApiConstants}from '../api/ApiConstants'
import {ZoteroItem,ApiResponse} from '../models/ZoteroModels'

//封装与Zotero API的所有交互逻辑，提供凭证验证、文献获取等方法
export class ZoteroApiClient{
  private userId:string='';
  private apiKey:string='';

  //构造函数，初始化凭证
  constructor(userId:string,apiKey:string) {
    this.userId=userId;
    this.apiKey=apiKey;
  }

  //设置、更新用户凭证
  setCredentials(userId:string,apiKey:string):void{
    this.userId=userId;
    this.apiKey=apiKey;
  }

  //构建http请求头
  private buildHeader():Record<string,string>{
    const headers:Record<string,string>={
      //设置内容类型为Json格式
      'Content-Type':'application/json'
    };

    if(this.apiKey&&this.apiKey!==''){
      headers['Zotero-API-Key']=this.apiKey;//作为 HTTP 头的形式为Zotero-API-Key: P9NiFoyLeZu2bZNvvuQPDWsd
    }

    //返回构建好的请求头
    return headers;
  }

  // 修改通用GET请求方法，获取响应头中的版本号
  private async get<T>(url: string): Promise<ApiResponse> {
    const httpRequest = http.createHttp();

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: this.buildHeader(),
        connectTimeout: 30000,
        readTimeout: 30000
      });

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result as string) as T;

        // ✅ 修复：先断言 header 为 Record<string, string> 类型
        const headers = response.header as Record<string, string>;
        const lastVersionHeader = headers['Last-Modified-Version'];
        const lastVersion = lastVersionHeader ? parseInt(lastVersionHeader) : undefined;

        return {
          success: true,
          data: data as ZoteroItem[],
          lastVersion: lastVersion
        };
      } else if (response.responseCode === 304) {
        return {
          success: true,
          isNotModified: true
        };
      } else if (response.responseCode === 403) {
        return {
          success: false,
          error: 'API Key无效或无权限访问'
        };
      } else {
        return {
          success: false,
          error: `请求失败，状态码：${response.responseCode}`
        };
      }
    } catch (err) {
      const error = err as Error;
      console.error(`请求异常: ${error.message}`);
      return {
        success: false,
        error: `网络请求失败：${error.message}`
      };
    } finally {
      httpRequest.destroy();
    }
  }

  //验证用户凭证是否有效
  async verifyCredentials(): Promise<ApiResponse> {
    // 检查用户ID是否为空
    if (!this.userId || this.userId === '') {
      // 返回失败响应，提示需要输入用户ID
      return {
        success: false,
        error: '请输入User ID'
      };
    }

    // 检查API密钥是否为空
    if (!this.apiKey || this.apiKey === '') {
      // 返回失败响应，提示需要输入API Key
      return {
        success: false,
        error: '请输入API Key'
      };
    }

    // 构建验证URL（只请求1条数据，最小化网络开销）
    const url = ApiConstants.getVerifyUrl(this.userId);
    // 输出验证URL到控制台（用于调试）
    console.info(`验证URL: ${url}`);

    // 发送GET请求验证凭证
    const response = await this.get<ZoteroItem[]>(url);

    // 如果请求成功且有数据返回
    if (response.success && response.data) {
      // 返回成功响应（不需要返回具体数据，只表示验证通过）
      return {
        success: true,
        error: undefined
      };
    }

    // 如果请求失败，直接返回失败响应
    return response;
  }

  // 修改 fetchItems，保存版本号
  async fetchItems(since?: number): Promise<ApiResponse> {
    if (!this.userId || this.userId === '') {
      return {
        success: false,
        error: 'User ID未设置'
      };
    }

    const url = ApiConstants.getUserItemsUrl(this.userId, since);
    console.info(`请求URL: ${url}`);
    const response = await this.get<ZoteroItem[]>(url);

    if (response.success && response.data) {
      let maxVersion = 0;
      for (const item of response.data) {
        if (item.version > maxVersion) {
          maxVersion = item.version;
        }
      }

      return {
        success: true,
        data: response.data,
        totalResults: maxVersion,
        lastVersion: response.lastVersion  // ✅ 传递服务器版本号
      };
    }

    // ✅ 处理304无更新情况
    if (response.isNotModified) {
      return {
        success: true,
        isNotModified: true,
        data: []
      };
    }

    return response;
  }

}