//Api常量类，集中管理Zotero API相关的配置和URL构建方法
//Zotero API文档: https://www.zotero.org/support/dev/web_api/v3/start

export class ApiConstants {
  static readonly BASE_URL = 'https://api.zotero.org'
  static readonly API_VERSION = 3;    //Zotero API的基础url地址
  static readonly DEFAULT_LIMIT = 100; //默认的单词请求获取数据条数限制（Zotero API建议最大100条）

  static getUserItemsUrl(userId: string, since?: number, limit: number = this.DEFAULT_LIMIT): string {
    let url = `${ApiConstants.BASE_URL}/users/${userId}/items?format=json&v=${ApiConstants.API_VERSION}&limit=${limit}`;
    if (since && since > 0) {
      url += `&since=${since}`;
    }

    return url;
  }

  static getVerifyUrl(userId: string): string {
    // 请求限制limit=1，只获取1条数据即可验证API Key的有效性
    // 这样可以最小化网络传输和数据解析的开销
    return `${ApiConstants.BASE_URL}/users/${userId}/items?format=json&v=${ApiConstants.API_VERSION}&limit=1`;
  }
}