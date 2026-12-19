/** Preserve the complete requested name, including any user-supplied numbering. */
export function allocateDocumentName(requested: string, entries: string[]): string {
  if (!requested.trim() || requested === '.' || requested === '..' ||
    requested.includes('/') || requested.includes('\\') || requested.includes('\0')) {
    throw new Error('Invalid document name');
  }
  const occupied = new Set<string>(entries);
  if (!occupied.has(requested)) return requested;

  const dot = requested.lastIndexOf('.');
  const split = dot > 0 && dot < requested.length - 1 ? dot : requested.length;
  const stem = requested.substring(0, split);
  const extension = requested.substring(split);
  let number = 1;
  while (occupied.has(stem + '-' + number + extension)) number++;
  return stem + '-' + number + extension;
}
