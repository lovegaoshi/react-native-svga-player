import codegenNativeComponent from 'react-native/Libraries/Utilities/codegenNativeComponent';
import codegenNativeCommands from 'react-native/Libraries/Utilities/codegenNativeCommands';

export const Commands = codegenNativeCommands({
  supportedCommands: [
    'startAnimation',
    'pauseAnimation',
    'stopAnimation',
    'stepToFrame',
    'stepToPercentage',
  ],
});

export default codegenNativeComponent('RNSvgaPlayer');
