import React from 'react'
import { ViewProps } from 'react-native'
import RNSvgaPlayerNative, {
  Commands,
} from './src/RNSvgaPlayerNativeComponent'

export interface SVGAPlayerProps extends ViewProps {
  onFinished?: () => void
  onFrame?: (value: number) => void
  onPercentage?: (value: number) => void
  source: string
  loops?: number
  clearsAfterStop?: boolean
}

interface SVGAPlayerState {
  source?: string
}

export default class SVGAPlayer extends React.Component<
  SVGAPlayerProps,
  SVGAPlayerState
> {
  private nativeRef = React.createRef<React.ElementRef<typeof RNSvgaPlayerNative>>()

  constructor(props: Readonly<SVGAPlayerProps>) {
    super(props)
    this.state = {}
  }

  private getRef() {
    return this.nativeRef.current as any
  }

  load(source: string) {
    this.setState({ source })
  }

  startAnimation() {
    const ref = this.getRef()
    if (ref) Commands.startAnimation(ref)
  }

  pauseAnimation() {
    const ref = this.getRef()
    if (ref) Commands.pauseAnimation(ref)
  }

  stopAnimation() {
    const ref = this.getRef()
    if (ref) Commands.stopAnimation(ref)
  }

  stepToFrame(toFrame: number, andPlay: boolean) {
    const ref = this.getRef()
    if (ref) Commands.stepToFrame(ref, toFrame, andPlay)
  }

  stepToPercentage(toPercentage: number, andPlay: boolean) {
    const ref = this.getRef()
    if (ref) Commands.stepToPercentage(ref, toPercentage, andPlay)
  }

  componentWillUnmount() {
    const ref = this.getRef()
    if (ref) {
      try {
        Commands.stopAnimation(ref)
      } catch (e) {
        // noop
      }
    }
  }

  render() {
    if (!this.props.source && !this.state.source) {
      return null
    }

    const { onFinished, onFrame, onPercentage, source, ...rest } = this.props

    return (
      <RNSvgaPlayerNative
        ref={this.nativeRef}
        {...rest}
        source={this.state.source ?? source}
        onFinished={onFinished ? (_e: any) => onFinished() : undefined}
        onFrame={
          onFrame
            ? (e: any) => onFrame((e?.nativeEvent?.value as number) ?? 0)
            : undefined
        }
        onPercentage={
          onPercentage
            ? (e: any) =>
                onPercentage((e?.nativeEvent?.value as number) ?? 0)
            : undefined
        }
      />
    )
  }
}
