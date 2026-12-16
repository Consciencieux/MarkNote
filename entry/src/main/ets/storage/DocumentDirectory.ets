import { common } from '@kit.AbilityKit';
import { fileIo, fileUri, fileShare, picker } from '@kit.CoreFileKit';
import { LocalState } from './LocalState';
import { BrowseItem } from '../model/Document';
import { FormatRegistry } from '../document/FormatRegistry';

/**
 * The app's ordinary documents live in the user-visible Download/MarkNote directory.
 * Picker owns creation and authorization of that directory.
 */
export class DocumentDirectory {
  static parentUri(uri: string): string {
    try {
      if (!uri.startsWith('file://')) return '';
      const path = new fileUri.FileUri(uri).path;
      const separator = path.lastIndexOf('/');
      return separator > 0 ? new fileUri.FileUri(path.substring(0, separator)).toString() : '';
    } catch {
      return '';
    }
  }

  static async addFolder(context: common.UIAbilityContext): Promise<string> {
    const options = new picker.DocumentSelectOptions();
    options.selectMode = picker.DocumentSelectMode.FOLDER;
    const result = await new picker.DocumentViewPicker(context).select(options);
    if (result.length === 0) return '';
    const uri = result[0];
    await fileShare.persistPermission([{
      uri: uri,
      operationMode: fileShare.OperationMode.READ_MODE | fileShare.OperationMode.WRITE_MODE
    }]);
    await fileShare.activatePermission([{
      uri: uri,
      operationMode: fileShare.OperationMode.READ_MODE | fileShare.OperationMode.WRITE_MODE
    }]);
    return uri;
  }

  static async defaultUri(context: common.UIAbilityContext): Promise<string> {
    const saved = await DocumentDirectory.savedDefaultUri(context);
    if (saved.length > 0) return saved;
    const options = new picker.DocumentSaveOptions();
    options.pickerMode = picker.DocumentPickerMode.DOWNLOAD;
    const result = await new picker.DocumentViewPicker(context).save(options);
    const uri = result.length > 0 ? result[0] : '';
    if (uri.length === 0) return '';
    await LocalState.writeDefaultDirectory(context, uri);
    return uri;
  }

  /** Read the configured folder without opening a picker. */
  static async savedDefaultUri(context: common.UIAbilityContext): Promise<string> {
    const saved = await LocalState.readDefaultDirectory(context);
    if (saved.length === 0) return '';
    try {
      await fileIo.listFile(new fileUri.FileUri(saved).path);
      return saved;
    } catch {
      await LocalState.writeDefaultDirectory(context, '');
      return '';
    }
  }

  static async names(directoryUri: string): Promise<string[]> {
    if (directoryUri.length === 0) return [];
    const path = new fileUri.FileUri(directoryUri).path;
    const entries = await fileIo.listFile(path);
    const names: string[] = [];
    for (let index = 0; index < entries.length; index++) {
      const entry = entries[index];
      names.push(entry.substring(entry.lastIndexOf('/') + 1));
    }
    return names;
  }

  static async list(directoryUri: string): Promise<BrowseItem[]> {
    const path = new fileUri.FileUri(directoryUri).path;
    const names = await fileIo.listFile(path);
    const result: BrowseItem[] = [];
    for (let index = 0; index < names.length; index++) {
      const name = names[index];
      const childPath = path + '/' + name;
      let isDirectory = false;
      try {
        isDirectory = (await fileIo.stat(childPath)).isDirectory();
      } catch {
        continue;
      }
      if (!isDirectory && !FormatRegistry.isSupportedFilename(name)) continue;
      result.push(new BrowseItem(new fileUri.FileUri(childPath).toString(), name, isDirectory));
    }
    return result;
  }

  static availableName(filename: string, existing: string[]): string {
    const extensionAt = filename.lastIndexOf('.');
    const stem = extensionAt > 0 ? filename.substring(0, extensionAt) : filename;
    const extension = extensionAt > 0 ? filename.substring(extensionAt) : '';
    const occupied = new Set<string>();
    for (let index = 0; index < existing.length; index++) {
      occupied.add(existing[index].toLocaleLowerCase());
    }
    if (!occupied.has(filename.toLocaleLowerCase())) return filename;
    let suffix = 1;
    while (occupied.has((stem + '-' + String(suffix) + extension).toLocaleLowerCase())) suffix++;
    return stem + '-' + String(suffix) + extension;
  }
}
