// services/AuthService.ets
import { ZoteroApiClient } from '../network/ZoteroApiClient';
import { StorageHelper } from '../utils/StorageHelper';
import { AuthParams, AuthResponse,Credentials } from '../models/ZoteroModels';



export class AuthService {
  private static instance: AuthService;
  private apiClient: ZoteroApiClient | null = null;

  static getInstance(): AuthService {
    if (!AuthService.instance) {
      AuthService.instance = new AuthService();
    }
    return AuthService.instance;
  }

  // 登录验证
  async login( params: AuthParams): Promise<AuthResponse> {
    try {
      this.apiClient = new ZoteroApiClient(params.userId, params.apiKey);

      const verifyResult = await this.apiClient.verifyCredentials();

      if (!verifyResult.success) {
        return {
          success: false,
          message: verifyResult.error || '验证失败'
        };
      }

      await StorageHelper.saveCredentials(params.userId, params.apiKey);

      return {
        success: true,
        message: '登录成功',
        userId: params.userId
      };

    } catch (err) {
      const error = err as Error;
      console.error(`登录异常: ${error.message}`);
      return {
        success: false,
        message: `登录失败: ${error.message}`
      };
    }
  }

  // 检查是否已登录
  async isLoggedIn(): Promise<boolean> {
    const userId = await StorageHelper.getUserId();
    const apiKey = await StorageHelper.getApiKey();
    return userId !== '' && apiKey !== '';
  }

  // 获取已保存的凭证
  async getSavedCredentials(): Promise<Credentials> {
    const userId = await StorageHelper.getUserId();
    const apiKey = await StorageHelper.getApiKey();
    return { userId, apiKey };
  }

  // 获取API客户端（不需要 context，因为不涉及存储）
  getApiClient(): ZoteroApiClient | null {
    return this.apiClient;
  }

  // 登出 - 添加 context 参数
  async logout(): Promise<void> {
    await StorageHelper.clearAll();
    this.apiClient = null;
  }
}