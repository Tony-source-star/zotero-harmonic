// entry/src/main/ets/pages/components/BottomNavBar.ets

@Component
export struct BottomNavBarComponent {
  @Prop currentIndex: number = 0;
  onTabChange?: (index: number) => void;

  private tabs: TabItem[] = [
    { title: '文献库', icon: 'folder', index: 0 },
    { title: '标签', icon: 'tag', index: 1 },
    { title: '个人', icon: 'person', index: 2 }
  ];

  build() {
    Row() {
      ForEach(this.tabs, (tab: TabItem) => {
        this.TabItemBuilder(tab)
      })
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.SpaceAround)
    .backgroundColor('#FFFFFF')
    .border({ width: { top: 0.5 }, color: '#E5E5E5' })
  }

  @Builder
  TabItemBuilder(tab: TabItem) {
    Column() {
      Image($r(`sys.symbol.${tab.icon}`))
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === tab.index ? '#007AFF' : '#999999')
      Text(tab.title)
        .fontSize(11)
        .fontColor(this.currentIndex === tab.index ? '#007AFF' : '#999999')
        .margin({ top: 4 })
    }
    .padding({ top: 8, bottom: 8 })
    .onClick(() => {
      this.onTabChange?.(tab.index);
    })
  }
}

interface TabItem {
  title: string;
  icon: string;
  index: number;
}