// pages/DashboardPage.ets
import { AuthService } from '../services/AuthService';

@Builder
export function DashboardPageBuilder() {
  DashboardPage();
}

@Component
export struct DashboardPage {
  private navStack: NavPathStack = new NavPathStack();
  private authService: AuthService = AuthService.getInstance();
  @State userId: string = '';

  private showToast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({
        message: message,
        duration: 2000
      });
    } catch (err) {
      console.error(`Toast显示失败: ${JSON.stringify(err)}`);
    }
  }

  private async logout(): Promise<void> {
    await this.authService.logout();
    this.showToast('已登出');
    this.navStack.replacePathByName('SignInPage', null);
  }

  async aboutToAppear() {
    const credentials = await this.authService.getSavedCredentials();
    this.userId = credentials.userId;
  }

  build() {
    NavDestination() {
      Column({ space: 20 }) {
        Text('Zotero Dashboard')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 50 })

        Text(`欢迎，User ID: ${this.userId}`)
          .fontSize(16)
          .fontColor('#666666')

        Button('退出登录')
          .width('80%')
          .height(50)
          .fontSize(16)
          .backgroundColor('#DC3545')
          .onClick(() => {
            this.logout();
          })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .onReady((context: NavDestinationContext) => {
      this.navStack = context.pathStack;
    })
    .hideTitleBar(true)
  }
}