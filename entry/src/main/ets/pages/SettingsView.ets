import { pageScroll } from './PageScrollPolicy';
import { common } from '@kit.AbilityKit';
import { deviceInfo } from '@kit.BasicServicesKit';
import { fileUri } from '@kit.CoreFileKit';
import { AppText } from '../i18n/AppText';
import { DocumentFiles } from '../storage/DocumentFiles';
import { LocalState } from '../storage/LocalState';
import { SettingsGroupStyle, SettingsListRow } from './SettingsListRow';
import { LANGUAGE_VALUES } from '../i18n/AppLanguage';

export const THEME_VALUES: string[] = ['system', 'light', 'dark'];
export const CODE_THEME_VALUES: string[] = ['off', 'github', 'atom', 'vs'];
export { LANGUAGE_VALUES };

// Display only. The picker URI remains the source of truth for storage and grants.
// https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/user-file-uri-intro/
export function folderLabel(directory: string, includeDevice: boolean): string {
  const download = DocumentFiles.downloadDirectoryUri;
  const uri = directory || download;
  const appName = AppText.text($r('app.string.EntryAbility_label'));
  let relative = 'Download/' + appName;
  if (uri) {
    const folder = new fileUri.FileUri(uri);
    const root = '/storage/Users/currentUser/';
    const path = folder.path;
    if (folder.authority !== 'docs' || !path.startsWith(root)) return path || folder.name;
    relative = path.substring(root.length);
    if (download && (uri === download || uri.startsWith(download + '/'))) {
      const base = new fileUri.FileUri(download).path;
      relative = base.substring(root.length, base.lastIndexOf('/') + 1) + appName + path.substring(base.length);
    }
  }
  if (!includeDevice && relative) return relative;
  const device = AppText.text(deviceInfo.deviceType === deviceInfo.DeviceTypes.TYPE_TABLET ?
    $r('app.string.folder_tablet') : $r('app.string.folder_phone'));
  return relative ? device + '/' + relative : device;
}

/** 二级页标题，和设置首页的行名一致。返回资源，标题栏会随语言刷新。 */
export function settingTitle(section: string): Resource {
  if (section === 'default-folder') return $r('app.string.default_folder');
  if (section === 'language') return $r('app.string.settings_language');
  if (section === 'appearance') return $r('app.string.settings_appearance');
  if (section === 'code-theme') return $r('app.string.settings_code_theme');
  if (section === 'privacy') return $r('app.string.settings_privacy');
  if (section === 'license-list') return $r('app.string.settings_licenses');
  if (section === 'project-license') return $r('app.string.settings_project_license');
  if (section === 'licenses') return $r('app.string.settings_third_party');
  if (section === 'help') return $r('app.string.settings_help');
  if (section === 'feedback') return $r('app.string.settings_feedback');
  return $r('app.string.settings_about');
}

export function codeThemeLabel(choice: string): Resource {
  if (choice === 'off') return $r('app.string.code_theme_off');
  if (choice === 'atom') return $r('app.string.code_theme_atom');
  if (choice === 'vs') return $r('app.string.code_theme_vs');
  return $r('app.string.code_theme_github');
}

/** 把保存的主题取值翻成设置行右侧的资源。 */
export function themeLabel(choice: string): Resource {
  if (choice === 'light') return $r('app.string.theme_light');
  if (choice === 'dark') return $r('app.string.theme_dark');
  return $r('app.string.theme_system');
}

/** 把保存的语言取值翻成设置行右侧的资源。语言名称在各语言里都用自称。 */
export function languageLabel(choice: string): Resource {
  if (choice === 'zh-Hans') return $r('app.string.language_zh');
  if (choice === 'zh-Hant') return $r('app.string.language_zh_hant');
  if (choice === 'bo') return $r('app.string.language_bo');
  if (choice === 'en-US') return $r('app.string.language_en');
  if (choice === 'ja') return $r('app.string.language_ja');
  if (choice === 'ko') return $r('app.string.language_ko');
  if (choice === 'ru') return $r('app.string.language_ru');
  if (choice === 'ar') return $r('app.string.language_ar');
  if (choice === 'ug') return $r('app.string.language_ug');
  return $r('app.string.language_system');
}

/**
 * 设置首页。这一层只放导航条目，正文在各自的二级页。
 */
@Component
export struct SettingsView {
  scroller: Scroller = new Scroller();
  private groupStyle: SettingsGroupStyle = new SettingsGroupStyle();
  /** @Link keeps the displayed theme in sync with the owner when returning from a detail page. */
  @Link theme: string;
  /** 导航页不会跟着首页的 @Link 重建，语言从 AppStorage 取。 */
  @StorageLink('marknote_language') language: string = 'default';
  @StorageLink('marknote_code_theme') codeTheme: string = 'github';
  @StorageLink('marknote_directory') directory: string = '';
  onOpen: (section: string) => void = (_section: string): void => {};

  aboutToAppear(): void {
    try {
      this.directory = LocalState.documentDirectory(this.getUIContext().getHostContext() as common.UIAbilityContext);
    } catch {
      this.getUIContext().getPromptAction().showToast({ message: $r('app.string.settings_read_failed') });
    }
  }

  build() {
    List({ spaceWidth: $r('sys.float.padding_level6'), scroller: this.scroller }) {
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        // 外观行直接绑定当前主题。键若跟着主题变化，ForEach 会拆掉原行再新建。
        // https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-rendering-control-foreach
        SettingsListRow({
          title: $r('app.string.settings_appearance'),
          value: themeLabel(this.theme),
          showArrow: true,
          onSelect: (): void => this.onOpen('appearance')
        })
        SettingsListRow({ title: $r('app.string.settings_code_theme'), value: codeThemeLabel(this.codeTheme),
          showArrow: true, onSelect: (): void => this.onOpen('code-theme') })
        // 切换界面语言时重新读取语言行的资源。
        ForEach([this.language], (choice: string) => {
          SettingsListRow({
            title: $r('app.string.settings_language'),
            value: languageLabel(choice),
            showArrow: true,
            onSelect: (): void => this.onOpen('language')
          })
        }, (choice: string) => choice)
      }.attributeModifier(this.groupStyle)
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        if (this.directory || canIUse('SystemCapability.FileManagement.UserFileService.FolderSelection')) {
          SettingsListRow({ title: $r('app.string.default_folder'),
            value: folderLabel(this.directory, false),
            showArrow: true, onSelect: (): void => this.onOpen('default-folder') })
        } else {
          SettingsListRow({ title: $r('app.string.default_folder'), value: folderLabel('', true) })
        }
      }.attributeModifier(this.groupStyle)
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        SettingsListRow({ title: $r('app.string.settings_help'), showArrow: true,
          onSelect: (): void => this.onOpen('help') })
        SettingsListRow({ title: $r('app.string.settings_feedback'), showArrow: true,
          onSelect: (): void => this.onOpen('feedback') })
      }.attributeModifier(this.groupStyle)
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        SettingsListRow({ title: $r('app.string.settings_privacy'), showArrow: true,
          onSelect: (): void => this.onOpen('privacy') })
        SettingsListRow({ title: $r('app.string.settings_about'), showArrow: true,
          onSelect: (): void => this.onOpen('about') })
      }.attributeModifier(this.groupStyle)
    }
    .attributeModifier(pageScroll)
    .width('100%')
    .height('100%')
  }
}
