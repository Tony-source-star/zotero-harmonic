// TestApi.ets
import { NonZoteroNoRedirectApi } from '../api/NonZoteroNoRedirectApi';

@Entry
@Component
struct TestApiPage {
  @State message: string = '点击测试';
  @State statusCode: number = 0;

  build() {
    Column() {
      Button('测试百度')
        .onClick(() => {
          this.testHead();
        })

      Text(`状态码: ${this.statusCode}`)
      Text(this.message)
    }
  }

  async testHead() {
    this.message = '测试中...';
    const api = new NonZoteroNoRedirectApi();
    this.statusCode = await api.sendHead('https://www.baidu.com');
    this.message = '测试完成';
  }
}