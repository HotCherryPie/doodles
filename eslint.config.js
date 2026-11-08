import { getTsConfigIncludedFiles } from '@(67)/configs.js/utils';

import { base } from './eslint.config.base.js';

export default base({ tooling: getTsConfigIncludedFiles('./tsconfig.tooling.json') }, [
  {
    name: 'common',
    rules: {
      'unicorn/consistent-boolean-name': ['error', { prefixes: { with: true } }],
    },
  },
  {
    name: 'override-for-doodles-index',
    files: ['./src/doodles/*/index.ts'],
    rules: {
      'import/no-default-export': 'off',
    },
  },
]);
