const path = require('path');

module.exports = {
  preset: '@react-native/jest-preset',
  // The preset only transforms `react-native`/`@react-native*` packages; the
  // library entry point is untranspiled ESM, so opt it in explicitly.
  transformIgnorePatterns: [
    'node_modules/(?!(jest-)?react-native|@react-native(-community)?|react-native-svga-player)',
  ],
  // `react-native-svga-player` is linked via Yarn's `portal:` protocol, so
  // Jest realpaths it to the repo root, which has no node_modules of its own.
  // Fall back to the example's node_modules for bare imports (react, etc.)
  // made from library source.
  moduleDirectories: ['node_modules', path.join(__dirname, 'node_modules')],
};
