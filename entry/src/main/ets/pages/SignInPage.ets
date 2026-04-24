import { common } from "@kit.AbilityKit";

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
            // ✅ 当输入框有内容或获得焦点时显示标签
            if (this.userKey !== '' || this.isUserKeyFocused) {
              Text('User Key')
                .fontSize(12)
                .fontColor(this.isUserKeyFocused ? '#3568D9' : '#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ left: 4 })
            }

            TextInput({ placeholder: 'userkey', text: this.userKey })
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
              //传入id和key进行网络验证登录账号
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
            context.openLink('https://www.zotero.org/about', { appLinkingOnly: false })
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

