// entry/src/main/ets/pages/RootPage.ets
// 注意：不需要 import NavDestination 和 NavPathStack！

@Entry
@Component
struct RootPage {
  // 直接创建 NavPathStack 实例，无需导入
  private navStack: NavPathStack = new NavPathStack();

  // 这会在页面加载时调用
  aboutToAppear() {
    this.navStack.pushPathByName('OnboardingPage', null);
  }

  build() {
    Navigation(this.navStack) {
      Column() {
        Image($r('app.media.iu_launcher'))
          .width(100)
          .height(100)
        LoadingProgress()
          .width(40)
          .height(40)
          .margin({ top: 20 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}