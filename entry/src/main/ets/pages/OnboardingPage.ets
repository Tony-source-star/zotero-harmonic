import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

// 导出页面构建器函数，用于在路由中注册该页面
@Builder
export function OnboardingPageBuilder() {
  OnboardingPage();
}

//定义轮播项的数据结构
interface OnboardingItem{
  imageResource:Resource;
  title:string;
  description:string;
}

//导出OnboardingPage组件
@Component
export struct OnboardingPage {
  private  navStack: NavPathStack=new NavPathStack(); //接收导航栈，用于页面跳转
  @State currentIndex:number=0; //当前显示的是第几个轮播项，初始为0
  private swiperController:SwiperController=new SwiperController();
  //控制器，用于控制轮播

  //轮播数据数组
  private onboardingData:OnboardingItem[]=[
    {
      imageResource:$r('app.media.onboarding_access'),
      title:'Organize research however you want',
      description:'Sort your items into collections and tag them with keywords'
    },
    {
      imageResource:$r('app.media.onboarding_annotate'),
      title:'Highlight and take notes',
      description:'Annotate directly in your PDFs as you read them.'
    },
    {
      imageResource:$r('app.media.onboarding_share'),
      title:'Tap to collect',
      description:'Save articles and books directly from the web,including their PDFs and full metadata.'
    },
    {
      imageResource:$r('app.media.onboarding_sync'),
      title:'Synchronize and collaborate across devices',
      description:'Keep your reading and notes seamlessly up to date'
    },
  ]


  build() {
    NavDestination() { //导航目标容器，表示这是一个可导航的页面
      Column(){
            Swiper(this.swiperController){
              ForEach(this.onboardingData,(item:OnboardingItem,index)=>{
                Column(){
                  Image(item.imageResource)
                    .height(350)
                    .objectFit(ImageFit.Contain)//图片适应方式：保持比例完整显示

                  Column({space:5}){
                    //标题文字
                    Text(item.title)
                      .fontSize(22)
                      .fontWeight(FontWeight.Medium)
                      .textAlign(TextAlign.Center)

                    //描述文字
                    Text(item.description)
                      .fontSize(16)
                      .textAlign(TextAlign.Center)
                      .fontColor('#ff808080')
                  }
                  .width('100%')
                  .padding({left:50,right:50,bottom:50})
                }
                .margin({top:50})
                .width('100%')
                .justifyContent(FlexAlign.Center)
              })
            }
            .width('100%')
            .height('600')
            .loop(false) //不循环
            .autoPlay(false) //不自动播放
            .indicator(true)        // indicator: true 显示底部的分页指示器（小圆点）
            .indicatorStyle({       // 自定义分页指示器的样式
              color: '#CCCCCC',
              selectedColor: '#ff353535'
            })
            .onChange((index: number) => {  // 监听滑动切换事件
              this.currentIndex = index;     // 当切换时，更新当前索引
            })

        //按钮区
        Column({space:5}){
              Button('Sign In')
                .width('100%')
                .height(44)
                .fontSize(16)
                .backgroundColor('#3568D9')
                .border({ width: 1, color: '#3568D9' })
                .onClick(()=>{
                  this.navStack.pushPathByName('SignInPage',null);
                })
              Button('Sign Up')
                .width('100%')
                .height(44)
                .fontSize(16)
                .backgroundColor('#FFFFFF')
                .fontColor('#ff525358')
                .border({ width: 1, color: '#ffcacbd0' })
                .onClick(() => {
                  this.navStack.pushPathByName('SignUpPage', null);
                })

        }
        .padding(10)

        //超链接
        Text('About Zotero')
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
      .width('100%')
      .alignItems(HorizontalAlign.Center)

    }
    .onReady((context:NavDestinationContext)=>{
      this.navStack=context.pathStack;
    })//子页面通过context.pathStack获取
    .hideTitleBar(true)
    .width('100%')
    .height('100%')

  }
}