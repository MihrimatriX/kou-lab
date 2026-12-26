const reactNativeConfig = require('@react-native/eslint-config/flat');

module.exports = [
  {ignores: ['android/**', 'node_modules/**', '.eslintrc.js']},
  ...reactNativeConfig,
];
