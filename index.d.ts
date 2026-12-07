import React from 'react';
import { ViewProps } from 'react-native';

export interface SVGAPlayerProps extends ViewProps {
  onFinished?: () => void;
  onFrame?: (value: number) => void;
  onPercentage?: (value: number) => void;
  source: string;
  loops?: number;
  clearsAfterStop?: boolean;
}

interface SVGAPlayerState {
  source?: string;
}

export default class SVGAPlayer extends React.Component<SVGAPlayerProps, SVGAPlayerState> {
  constructor(props: Readonly<SVGAPlayerProps>);
  load(source: string): void;
  startAnimation(): void;
  pauseAnimation(): void;
  stopAnimation(): void;
  stepToFrame(toFrame: number, andPlay: boolean): void;
  stepToPercentage(toPercentage: number, andPlay: boolean): void;
  componentWillUnmount(): void;
  render(): JSX.Element | null;
}
