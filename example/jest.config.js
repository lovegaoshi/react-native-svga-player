module.exports = {
  preset: '@react-native/jest-preset',
  // The preset only transforms `react-native`/`@react-native*` packages; the
  // library entry point is untranspiled ESM, so opt it in explicitly.
  transformIgnorePatterns: [
    'node_modules/(?!(jest-)?react-native|@react-native(-community)?|react-native-svga-player)',
  ],
};
