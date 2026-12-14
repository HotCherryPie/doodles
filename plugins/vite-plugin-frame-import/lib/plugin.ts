/* eslint-disable unicorn/no-this-outside-of-class */
import { createHash } from 'node:crypto';
import path from 'node:path';

import { build, normalizePath } from 'vite';
import type { Plugin, PluginOption, ResolvedConfig } from 'vite';

const QUERY = '?frame';
const PREFIX = '\0vite-frame:';

type Files = Map<string, Buffer>;

interface FrameBuild {
  hash: string;
  files: Files;
  watchFiles: string[];
}

interface FrameOptions {
  /**
   * Preserve non-relative imports inside inline
   * module scripts.
   */
  preserveNonRelativeImports?: boolean;

  /**
   * Additional plugins for each independent build.
   * Return fresh plugin instances.
   */
  plugins?: (filename: string) => PluginOption[];
}

function hashString(value: string): string {
  return createHash('sha256').update(value).digest('hex').slice(0, 16);
}

function hashFiles(files: Files): string {
  const hash = createHash('sha256');

  // eslint-disable-next-line unicorn/no-unreadable-for-of-expression
  for (const name of files
    .keys()
    .toArray()
    .toSorted((a, b) => a.localeCompare(b))) {
    // eslint-disable-next-line ts/no-non-null-assertion
    const source = files.get(name)!;

    hash.update(JSON.stringify([name, source.length]));
    hash.update(source);
  }

  return hash.digest('hex').slice(0, 16);
}

function encodePath(filename: string): string {
  return filename
    .split('/')
    .map((element) => encodeURIComponent(element))
    .join('/');
}

function isRelativeImport(source: string): boolean {
  return source.startsWith('./') || source.startsWith('../');
}

/**
 * Prevent Vite from removing an entry chunk that
 * contains only side-effect imports.
 *
 * This matters when those imports are external
 * bare specifiers resolved through an import map.
 */
function preserveEntryChunk(): Plugin {
  return {
    name: 'vite-frame:preserve-entry',

    generateBundle: {
      order: 'pre',

      handler(_, bundle) {
        for (const item of Object.values(bundle)) {
          if (item.type === 'chunk' && item.isEntry) {
            item.code += '\nexport {};\n';
          }
        }
      },
    },
  };
}

/**
 * Perform a completely independent Vite build.
 */
async function buildFrame(
  filename: string,
  parent: ResolvedConfig,
  options: FrameOptions,
): Promise<FrameBuild> {
  const root = path.dirname(filename);
  const watchFiles = new Set<string>([filename]);

  const isPreserveImports = options.preserveNonRelativeImports ?? true;

  const result = await build({
    // Do not recursively load the parent Vite config.
    configFile: false,

    root,
    mode: parent.mode,

    // Make the entire output relocatable.
    base: './',

    publicDir: false,
    logLevel: 'warn',

    plugins: [
      ...(options.plugins?.(filename) ?? []),

      ...(isPreserveImports ? [preserveEntryChunk()] : []),

      {
        name: 'vite-frame:watch-files',

        buildEnd() {
          for (const id of this.getModuleIds()) {
            if (id.startsWith('\0')) {
              continue;
            }

            // eslint-disable-next-line ts/no-non-null-assertion
            const file = id.split('?', 1)[0]!;

            if (path.isAbsolute(file)) {
              watchFiles.add(normalizePath(file));
            }
          }
        },
      },
    ],

    build: {
      write: false,
      // eslint-disable-next-line unicorn/no-null
      watch: null,

      emptyOutDir: false,
      copyPublicDir: false,

      assetsDir: 'assets',
      assetsInlineLimit: 0,

      sourcemap: false,
      modulePreload: false,

      rollupOptions: {
        input: filename,

        makeAbsoluteExternalsRelative: false,

        external(source, importer, isResolved) {
          if (!isPreserveImports || !importer || isResolved) {
            return false;
          }

          // Restrict externalization to inline module
          // scripts belonging to this HTML document.
          const isInlineScript =
            normalizePath(importer).startsWith(`${filename}?html-proxy`)
            && importer.endsWith('.js');

          return isInlineScript && !isRelativeImport(source);
        },

        output: {
          format: 'es',
          entryFileNames: 'assets/[name]-[hash].js',
          chunkFileNames: 'assets/[name]-[hash].js',
          assetFileNames: 'assets/[name]-[hash][extname]',
        },
      },
    },
  });

  if (Array.isArray(result) || !('output' in result)) {
    throw new Error(`Unexpected frame build output: ${filename}`);
  }

  const files: Files = new Map();

  for (const item of result.output) {
    const source = item.type === 'chunk' ? item.code : item.source;

    files.set(item.fileName, Buffer.from(source));
  }

  // Always expose the built document as index.html,
  // regardless of its original filename.
  const htmlName = path.basename(filename);
  const html = files.get(htmlName);

  if (!html) {
    throw new Error(`Frame build did not emit HTML: ${filename}`);
  }

  if (htmlName !== 'index.html') {
    files.delete(htmlName);
    files.set('index.html', html);
  }

  return {
    hash: hashFiles(files),
    files,
    watchFiles: [...watchFiles],
  };
}

export function pluginFrame(options: FrameOptions = {}): Plugin {
  let config: ResolvedConfig;

  const buildCache = new Map<string, Promise<FrameBuild>>();

  const emitted = new Map<string, string>();
  const frameReferences = new Set<string>();

  function getDevelopmentPrefix(): string {
    const base = new URL(config.base || '/', 'http://localhost').pathname;

    return `${base.replace(/\/$/, '')}/__vite_frame/`;
  }

  return {
    name: 'vite:frame',
    enforce: 'pre',

    configResolved(resolvedConfig) {
      config = resolvedConfig;
    },

    buildStart() {
      buildCache.clear();
      emitted.clear();
      frameReferences.clear();
    },

    async resolveId(source, importer) {
      if (source.startsWith(PREFIX)) {
        return source;
      }

      if (!source.endsWith(`.html${QUERY}`)) {
        return;
      }

      const htmlPath = source.slice(0, -QUERY.length);

      const resolved = await this.resolve(htmlPath, importer, {
        skipSelf: true,
      });

      if (!resolved || resolved.external) {
        this.error(`Cannot resolve frame: ${source}`);
      }

      return PREFIX + normalizePath(resolved.id);
    },

    async load(id) {
      if (!id.startsWith(PREFIX)) {
        return;
      }

      const filename = id.slice(PREFIX.length);

      this.addWatchFile(filename);

      // Development: return a URL handled by our
      // middleware instead of emitting an asset.
      if (config.command === 'serve') {
        const key = hashString(filename);

        const url = `${getDevelopmentPrefix()}${key}/index.html`;

        return `export default ${JSON.stringify(url)};`;
      }

      // Production: deduplicate independent builds.
      let pending = buildCache.get(filename);

      if (!pending) {
        pending = buildFrame(filename, config, options);
        buildCache.set(filename, pending);
      }

      const result = await pending;

      for (const file of result.watchFiles) {
        this.addWatchFile(file);
      }

      const name = path.basename(filename, '.html');

      const outputDirection = path.posix.join(
        config.build.assetsDir,
        `${name}-${result.hash}`,
      );

      let htmlReference: string | undefined;

      // Emit the complete independent build as assets
      // of the parent build.
      for (const [name, source] of result.files) {
        const fileName = path.posix.join(outputDirection, name);

        let referenceId = emitted.get(fileName);

        if (!referenceId) {
          referenceId = this.emitFile({
            type: 'asset',
            fileName,
            source,
          });

          emitted.set(fileName, referenceId);
        }

        if (name === 'index.html') {
          htmlReference = referenceId;
        }
      }

      if (!htmlReference) {
        this.error(`Missing frame HTML: ${filename}`);

        // @ts-expect-error only for type narrowing.
        return;
      }

      frameReferences.add(htmlReference);

      return `
        export default
          import.meta.ROLLUP_FILE_URL_${htmlReference};
      `;
    },

    /**
     * Resolve the frame URL using the parent base.
     */
    resolveFileUrl: {
      order: 'pre',

      handler({ referenceId, fileName, relativePath }) {
        if (!frameReferences.has(referenceId)) {
          return;
        }

        if (config.base === './' || config.base === '') {
          return `
            new URL(
              ${JSON.stringify(encodePath(relativePath))},
              import.meta.url
            ).href
          `;
        }

        return JSON.stringify(config.base + encodePath(fileName));
      },
    },
  };
}
