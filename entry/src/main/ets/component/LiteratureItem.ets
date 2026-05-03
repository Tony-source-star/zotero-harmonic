// entry/src/main/ets/pages/components/LiteratureItem.ets

import { LiteratureItemDisplay } from '../models/ZoteroModels';

@Component
export struct LiteratureItemComponent {
  @Prop item: LiteratureItemDisplay;
  onItemClick?: () => void;
  onDetailClick?: () => void;
  onLinkClick?: () => void;

  build() {
    Row() {
      // ========== 左侧图标（根据文献类型） ==========
      Image($r(`sys.symbol.${this.item.itemTypeIcon}`))
        .width(24)
        .height(24)
        .fillColor(this.getItemIconColor())
        .margin({ right: 12 })

      // ========== 中间：文献信息 ==========
      Column() {
        // 标题
        Text(this.item.title)
          .fontSize(16)
          .fontColor('#333333')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // 作者和引用信息
        Text(this.item.citationDisplay)
          .fontSize(12)
          .fontColor('#999999')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .onClick(() => {
        this.onItemClick?.();
      })

      // ========== 右侧：操作图标 ==========
      Row({ space: 12 }) {
        // 链接图标（如果有URL或DOI）
        if (this.item.hasUrl) {
          Image($r('sys.symbol.link'))
            .width(20)
            .height(20)
            .fillColor('#007AFF')
            .onClick(() => {
              this.onLinkClick?.();
            })
        }

        // 详情图标
        Image($r('sys.symbol.info_circle'))
          .width(20)
          .height(20)
          .fillColor('#8E8E93')
          .onClick(() => {
            this.onDetailClick?.();
          })
      }
    }
    .width('100%')
    .height(72)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 0.5 }, color: '#E5E5E5' })
  }

  private getItemIconColor(): string {
    const colorMap: Record<string, string> = {
      'journalArticle': '#007AFF',
      'book': '#FF9500',
      'conferencePaper': '#34C759',
      'thesis': '#AF52DE',
      'webpage': '#00C7BE'
    };
    return colorMap[this.item.itemType] || '#666666';
  }
}