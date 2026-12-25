const { defineConfig } = require('eslint/config');
const expoConfig = require('eslint-config-expo/flat');

module.exports = defineConfig([
  expoConfig,
  { ignores: ['android/*', 'dist/*', '.expo/*'] },
  {
    // SMS content must never be logged. Tooling scripts are not affected.
    files: ['src/**/*.{ts,tsx}', 'modules/**/*.{ts,tsx}'],
    rules: { 'no-console': 'error' },
  },
]);
