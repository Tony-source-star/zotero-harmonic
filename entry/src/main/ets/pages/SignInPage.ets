import { common } from "@kit.AbilityKit";
import { BusinessError } from "@kit.BasicServicesKit";
import promptAction from '@ohos.promptAction';  // 添加：用于显示提示消息
import { AuthService } from '../services/AuthService';

@Builder
export function SignInPageBuilder(){
    SignInPage();
}

@Component
export struct SignInPage{
  private navStack:NavPathStack=new NavPathStack();
  @State userId:string='';
  @State userKey:string='';
  @State isUserIdFocused:boolean=false;
  @State isUserKeyFocused:boolean=false;
  //加载状态：登录时显示加载动画，防止重复提交
  @State isLoading: boolean = false;

  // 获取认证服务单例实例
  private authService: AuthService = AuthService.getInstance();

  //检查本地是否已保存凭证，如果有则自动填充
  async aboutToAppear() {
    try {
      // 获取本地保存的凭证
      const credentials = await this.authService.getSavedCredentials();
      if (credentials.userId) {
        this.userId = credentials.userId;      // 自动填充用户ID
      }
      if (credentials.apiKey) {
        this.userKey = credentials.apiKey;      // 自动填充API Key
      }
    } catch (err) {
      console.error(`加载保存凭证失败: ${JSON.stringify(err)}`);
    }
  }

  //显示错误提示
  private showToast(message: string): void {
    promptAction.showToast({
      message: message,
      duration: 2000  // 显示2秒
    });
  }

  //处理登录逻辑
  private async handleSignIn(): Promise<void> {
    // 1. 表单验证：检查User ID是否为空
    if (!this.userId || this.userId.trim() === '') {
      this.showToast('请输入 User ID');
      return;
    }

    // 2. 表单验证：检查API Key是否为空
    if (!this.userKey || this.userKey.trim() === '') {
      this.showToast('请输入 API Key');
      return;
    }

    // 3. 开启加载状态
    this.isLoading = true;

    try {
      // 4. 调用认证服务进行登录验证
      const result = await this.authService.login({
        userId: this.userId.trim(),
        apiKey: this.userKey.trim()
      });

      // 5. 处理登录结果
      if (result.success) {
        // 登录成功
        this.showToast('登录成功！');

        // 延迟0.5秒后跳转，让用户看到成功提示
        setTimeout(() => {
          // 使用路由替换当前页面（不能返回登录页）
          this.navStack.replacePathByName('DashboardPage', null);
        }, 500);
      } else {
        // 登录失败
        this.showToast(result.message);
      }

    } catch (err) {
      // 捕获未预期的异常
      const error = err as Error;
      console.error(`登录异常: ${error.message}`);
      this.showToast(`登录异常: ${error.message}`);
    } finally {
      // 无论成功还是失败，都要关闭加载状态
      this.isLoading = false;
    }
  }

  build() {
    NavDestination(){
      Column({space:20}){
        //顶部导航栏
        //todo:找一个叉号图标
        Row(){
          Image($r('app.media.item_type_statute'))
            .width(24)
            .height(24)
            .onClick(()=>{
              this.navStack.pop();
            })

          //空白填充：占据剩余空间，让返回按钮靠左
          Blank()
        }
        .width('100%')
        .padding({left:30,top:50})
        .height(56)

        //输入框
        Column({space:20}){

          Column({ space: 4 }) {
            // 当输入框有内容或获得焦点时显示标签
            if (this.userId !== '' || this.isUserIdFocused) {
              Text('User ID')
                .fontSize(12)
                .fontColor(this.isUserIdFocused ? '#3568D9' : '#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ left: 4 })
            }

            TextInput({ placeholder: 'userid', text: this.userId })
              .height(50)
              .type(InputType.Normal)
              .fontSize(16)
              .backgroundColor('#FFFFFF')  //白色背景（不透明）
              .placeholderColor('#999999')  //占位文字颜色
              .fontColor('#333333')         //输入文字颜色
              .border({
                width: 1,
                color: this.isUserIdFocused ? '#3568D9' : '#E0E0E0'  //聚焦时边框变蓝色
              })
              .borderRadius(8)              // 添加圆角
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((value: string) => {
                this.userId = value;
              })
              .onFocus(() => {
                this.isUserIdFocused = true;   //获得焦点
              })
              .onBlur(() => {
                this.isUserIdFocused = false;  //失去焦点
              })
          }

          // 用户Key输入框
          Column({ space: 4 }) {
            //当输入框有内容或获得焦点时显示标签
            if (this.userKey !== '' || this.isUserKeyFocused) {
              Text('User Key')
                .fontSize(12)
                .fontColor(this.isUserKeyFocused ? '#3568D9' : '#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ left: 4 })
            }

            TextInput({ placeholder: 'API key', text: this.userKey })
              .height(50)
              .type(InputType.Password)      //改为密码类型
              .fontSize(16)
              .backgroundColor('#FFFFFF')    //白色背景（不透明）
              .placeholderColor('#999999')   //占位文字颜色
              .fontColor('#333333')          //输入文字颜色
              .border({
                width: 1,
                color: this.isUserKeyFocused ? '#3568D9' : '#E0E0E0'  //聚焦时边框变蓝色
              })
              .borderRadius(8)               // 添加圆角
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((value: string) => {
                this.userKey = value;
              })
              .onFocus(() => {
                this.isUserKeyFocused = true;   //获得焦点
              })
              .onBlur(() => {
                this.isUserKeyFocused = false;  //失去焦点
              })
          }

        }
        .padding(10)

        //按钮区
        Column({space:5}){
          Button('Sign In')
            .width('100%')
            .height(50)
            .fontSize(16)
            .backgroundColor('#3568D9')
            .border({ width: 1, color: '#3568D9' })
            .onClick(()=>{
              this.handleSignIn();
            })
        }
        .padding(10)

        //超链接
        Text('Forgot Password?')
          .fontSize(14)
          .fontColor('#3568D9')  // 蓝色表示可点击
          .padding({ bottom: 30 })
          .onClick(() => {
            // 打开官网
            const context = getContext(this) as common.UIAbilityContext;
            context.openLink('https://www.zotero.org/settings/keys', { appLinkingOnly: false })
              .then(() => {
                console.info('跳转浏览器成功');
              })
              .catch((error: BusinessError) => {
                console.error(`跳转失败: ${error.code}, ${error.message}`);
              });
          })
      }
    }
    .onReady((context:NavDestinationContext)=>{
      this.navStack=context.pathStack;
    })
    .hideTitleBar(true)
  }

}

