/* eslint-disable unicorn/no-declarations-before-early-exit */
/* eslint-disable ts/no-non-null-assertion */

import fs from 'node:fs/promises';

import { consola } from 'consola';
import { colorize } from 'consola/utils';
import { dedent } from 'es-toolkit';
import pathe from 'pathe';
import { kebabCase } from 'scule';
import { arrayIncludes } from 'ts-extras';

import { createFile, DOODLES_DIRECTORY } from './utils.ts';

const kinds = ['html', 'vue'] as const;

type DoodleKind = (typeof kinds)[number];

await run();

async function run() {
  const selectedCollection = process.argv.at(2);
  const kind = process.argv.at(3);
  const rawName = process.argv.at(4);

  if (selectedCollection === undefined)
    throw new Error('No doodle collection provided.');
  if (!arrayIncludes(kinds, kind)) throw new Error('Unsupported doodle kind.');
  if (rawName === undefined) throw new Error('No doodle name provided.');

  const fixedName = rawName.trim().replaceAll(/\s+/g, '-');
  if (fixedName.length === 0) throw new Error('No doodle name provided.');

  const doodles = await getDoodles();

  const name = kebabCase(fixedName);
  const lastDoodle = doodles.at(-1)!;
  const lastDoodleNumber = lastDoodle.split('-', 1)[0]!;
  const numberPadding = lastDoodleNumber.length;
  const number = (+lastDoodleNumber + 1)
    .toString()
    .padStart(numberPadding, '0');
  const directoryName = `${number}-${name}`;
  const directory = pathe.join(
    DOODLES_DIRECTORY,
    selectedCollection,
    directoryName,
  );

  await Promise.all([
    createFile(
      pathe.join(directory, 'index.ts'),
      getIndexTsFileText(kind, rawName),
    ),
    createFile(pathe.join(directory, `index.${kind}`), getDoodleFileText(kind)),
  ]);

  consola.success(
    colorize(
      'green',
      `Doodle "${colorize('underline', directoryName)}" created!`,
    ),
  );
  consola.info(colorize('gray', pathe.join(directory, 'index.ts')));
  consola.info(colorize('gray', pathe.join(directory, `index.${kind}`)));
}

export async function getDoodles() {
  const entries = await Array.fromAsync(
    fs.glob(`${DOODLES_DIRECTORY}/[^@]*/*`, { withFileTypes: true }),
  );

  const folders = entries
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .toSorted((a, b) => a.localeCompare(b, undefined, { numeric: true }));

  return folders;
}

function getIndexTsFileText(kind: DoodleKind, name: string) {
  if (kind === 'html') {
    return dedent`
      import source from './index.html?url';

      export default {
        source,
        name: '${name}',
        size: [3, 3],
      } satisfies Doodle;

    `;
  }

  return dedent`
    import source from './index.vue';

    export default {
      source,
      name: '${name}',
    } satisfies Doodle;

  `;
}

function getDoodleFileText(kind: DoodleKind) {
  if (kind === 'html') {
    return dedent`
      <!doctype html>
      <html lang="en-001">
        <head>
          <style>
            body {
              min-height: 100vh;
              display: grid;
              place-items: center;
              margin: 0;
              font-family: sans-serif;
              box-sizing: border-box;
            }
          </style>
        </head>

        <body>
          <div></div>
        </body>
      </html>

    `;
  }

  return dedent`
    <script setup lang="ts">
    import { Cell } from '../../@shared';
    </script>

    <template>
      <Cell>
        <div></div>
      </Cell>
    </template>

    <style module>
    .it {
    }
    </style>

  `;
}
