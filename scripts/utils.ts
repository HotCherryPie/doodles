import fs from 'node:fs/promises';

import pathe from 'pathe';

function root(where: string) {
  return pathe.resolve(import.meta.dirname, '../', where);
}

export const ARTBOARDS_DIRECTORY = root('bits');
export const BITS_DIRECTORY = root('bits');
export const DOODLES_DIRECTORY = root('doodles');

export async function createFile(
  location: string,
  content: string,
): Promise<void> {
  if (!location.trim()) throw new TypeError('File location must not be empty.');
  await fs.mkdir(pathe.dirname(location), { recursive: true });
  await fs.writeFile(location, content, { encoding: 'utf8', flag: 'wx' });
}
