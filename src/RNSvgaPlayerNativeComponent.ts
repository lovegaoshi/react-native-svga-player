import type { HostComponent, ViewProps } from 'react-native';
import type {
  BubblingEventHandler,
  Double,
  Int32,
} from 'react-native/Libraries/Types/CodegenTypes';
import codegenNativeComponent from 'react-native/Libraries/Utilities/codegenNativeComponent';
import codegenNativeCommands from 'react-native/Libraries/Utilities/codegenNativeCommands';

type FrameEvent = Readonly<{
  value: Int32;
}>;

type PercentageEvent = Readonly<{
  value: Double;
}>;

type FinishedEvent = Readonly<{}>;

export interface NativeProps extends ViewProps {
  source?: string;
  loops?: Int32;
  clearsAfterStop?: boolean;
  onFinished?: BubblingEventHandler<FinishedEvent> | null;
  onFrame?: BubblingEventHandler<FrameEvent> | null;
  onPercentage?: BubblingEventHandler<PercentageEvent> | null;
}

type ComponentType = HostComponent<NativeProps>;

interface NativeCommands {
  startAnimation: (viewRef: React.ElementRef<ComponentType>) => void;
  pauseAnimation: (viewRef: React.ElementRef<ComponentType>) => void;
  stopAnimation: (viewRef: React.ElementRef<ComponentType>) => void;
  stepToFrame: (
    viewRef: React.ElementRef<ComponentType>,
    toFrame: Int32,
    andPlay: boolean,
  ) => void;
  stepToPercentage: (
    viewRef: React.ElementRef<ComponentType>,
    toPercentage: Double,
    andPlay: boolean,
  ) => void;
}

export const Commands: NativeCommands = codegenNativeCommands<NativeCommands>({
  supportedCommands: [
    'startAnimation',
    'pauseAnimation',
    'stopAnimation',
    'stepToFrame',
    'stepToPercentage',
  ],
});

export default codegenNativeComponent<NativeProps>('RNSvgaPlayer');
