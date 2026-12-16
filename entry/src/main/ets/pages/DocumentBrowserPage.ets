import { HdsNavDestination, HdsNavDestinationTitleMode, HdsNavigationMenuContentOptions } from '@kit.UIDesignKit';
import { ComposeListItem, IconType, LengthMetrics, SymbolGlyphModifier } from '@kit.ArkUI';
import { BrowseItem } from '../model/Document';
import { scrollingTitleBar, navigationMenuIcon } from './HdsMaterialStyles';
import { pageScroll } from './PageScrollPolicy';

/**
 * 作为 HdsNavigation 子路由使用系统标题栏和返回行为。目录行复用首页的 ComposeListItem；
 * 点击和长按挂在 ListItem 容器上，避免给 ComposeListItem 直接添加通用事件。
 * https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ui-design-hdsnavdestination/
 * https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-composelistitem/
 */
@Component
export struct DocumentBrowserPage {
  @StorageLink('marknote_language') language: string = 'default';
  @Prop items: BrowseItem[] = [];
  @Prop location: string = '';
  private scroller: Scroller = new Scroller();
  onItem: (item: BrowseItem) => void = (_item: BrowseItem): void => {};
  onMenu: () => void = (): void => {};
  onBack: () => void = (): void => {};

  private pageTitle(): ResourceStr {
    if (this.language.length === 0) return $r('app.string.home_browse');
    return this.location.length > 0 ? this.location : $r('app.string.home_browse');
  }

  private titleBar() {
    const menu: HdsNavigationMenuContentOptions = {
      value: [navigationMenuIcon($r('app.string.menu_more'), $r('sys.symbol.dot_grid_2x2'),
        'marknote-browser-more', (): void => this.onMenu())]
    };
    return scrollingTitleBar({ title: { mainTitle: this.pageTitle() }, menu: menu });
  }

  @Builder
  private BrowseRow(item: BrowseItem) {
    ComposeListItem({
      contentItem: {
        iconStyle: IconType.SYSTEM_ICON,
        symbolStyle: new SymbolGlyphModifier(item.directory ? $r('sys.symbol.folder') : $r('sys.symbol.doc_text')),
        primaryText: item.name
      }
    })
  }

  build() {
    HdsNavDestination() {
      List({ scroller: this.scroller, spaceWidth: $r('sys.float.padding_level6') }) {
        ForEach(this.items, (item: BrowseItem) => {
          if (item.directory) {
            ListItem() {
              this.BrowseRow(item)
            }
            .onClick(() => this.onItem(item))
          } else {
            ListItem() {
              this.BrowseRow(item)
            }
            .onClick(() => this.onItem(item))
          }
        }, (item: BrowseItem) => item.uri)
      }
      .height('100%')
      .margin({
        start: LengthMetrics.resource($r('sys.float.margin_left')),
        end: LengthMetrics.resource($r('sys.float.margin_right'))
      })
      .attributeModifier(pageScroll)
    }
    .titleBar(this.titleBar())
    .titleMode(HdsNavDestinationTitleMode.MINI)
    .onBackPressed(() => {
      this.onBack();
      return true;
    })
    .bindToScrollable([this.scroller])
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }

}
