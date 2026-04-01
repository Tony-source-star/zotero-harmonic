// api/NonZoteroNoRedirectApi.ets
import http from '@ohos.net.http';

export class NonZoteroNoRedirectApi {
  async sendHead(url: string): Promise<number> {
    const httpRequest = http.createHttp();

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.HEAD
      });

      return response.responseCode;
    } catch (error) {
      return -1; // 错误时返回-1
    }
  }
}