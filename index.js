import React from 'react';
import RNSvgaPlayerNative, { Commands } from './src/RNSvgaPlayerNativeComponent';

export default class SVGAPlayer extends React.Component {
  constructor(props) {
    super(props);
    this.state = {};
    this.nativeRef = React.createRef();
  }

  getRef() {
    return this.nativeRef.current;
  }

  load(source) {
    this.setState({ source });
  }

  startAnimation() {
    const ref = this.getRef();
    if (ref) Commands.startAnimation(ref);
  }

  pauseAnimation() {
    const ref = this.getRef();
    if (ref) Commands.pauseAnimation(ref);
  }

  stopAnimation() {
    const ref = this.getRef();
    if (ref) Commands.stopAnimation(ref);
  }

  stepToFrame(toFrame, andPlay) {
    const ref = this.getRef();
    if (ref) Commands.stepToFrame(ref, toFrame, !!andPlay);
  }

  stepToPercentage(toPercentage, andPlay) {
    const ref = this.getRef();
    if (ref) Commands.stepToPercentage(ref, toPercentage, !!andPlay);
  }

  componentWillUnmount() {
    const ref = this.getRef();
    if (ref) {
      try {
        Commands.stopAnimation(ref);
      } catch (e) {
        // noop
      }
    }
  }

  render() {
    if (!this.props.source && !this.state.source) {
      return null;
    }

    const { onFinished, onFrame, onPercentage, source, ...rest } = this.props;

    return React.createElement(RNSvgaPlayerNative, {
      ref: this.nativeRef,
      ...rest,
      source: this.state.source ?? source,
      onFinished: onFinished ? () => onFinished() : undefined,
      onFrame: onFrame ? (e) => onFrame(e?.nativeEvent?.value ?? 0) : undefined,
      onPercentage: onPercentage ? (e) => onPercentage(e?.nativeEvent?.value ?? 0) : undefined,
    });
  }
}
