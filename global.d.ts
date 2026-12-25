/* eslint-disable unicorn/name-replacements */
/* eslint-disable sonar/redundant-type-aliases */

import type { Component } from 'vue';

type Tag = 'ai-assisted';

declare global {
  export interface Doodle {
    source: string | Component;
    name: string;

    align?: 'stretch' | 'center';
    position?: readonly [x: number, y: number];
    size?: readonly [width: number, height: number];
    subgrid?: true;
    zIndex?: number;
    onClick?: 'remount';
    tags?: readonly [Tag, ...Tag[]];
  }

  /* Based on
   *  https://developer.mozilla.org/docs/Web/CSS/Reference/Values/Data_types#alphabetical_index_of_data_types
   */
  export declare namespace CSSValueType {
    /**
     * [`<absolute-size>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/absolute-size)
     */
    export type AbsoluteSize = string;

    /**
     * [`<alpha-value>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/alpha-value)
     */
    export type AlphaValue = string;

    /**
     * [`<angle>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/angle)
     */
    export type Angle = string;

    /**
     * [`<angle-percentage>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/angle-percentage)
     */
    export type AnglePercentage = string;

    /**
     * [`<axis>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/axis)
     */
    export type Axis = string;

    /**
     * [`<baseline-position>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/baseline-position)
     */
    export type BaselinePosition = string;

    /**
     * [`<basic-shape>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/basic-shape)
     */
    export type BasicShape = string;

    /**
     * [`<blend-mode>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/blend-mode)
     */
    export type BlendMode = string;

    /**
     * [`<box-edge>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/box-edge)
     */
    export type BoxEdge = string;

    /**
     * [`<calc-keyword>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/calc-keyword)
     */
    export type CalcKeyword = string;

    /**
     * [`<calc-sum>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/calc-sum)
     */
    export type CalcSum = string;

    /**
     * [`<color>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/color_value)
     */
    export type Color = string;

    /**
     * [`<color-interpolation-method>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/color-interpolation-method)
     */
    export type ColorInterpolationMethod = string;

    /**
     * [`<content-distribution>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/content-distribution)
     */
    export type ContentDistribution = string;

    /**
     * [`<content-position>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/content-position)
     */
    export type ContentPosition = string;

    /**
     * [`<corner-shape-value>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/corner-shape-value)
     */
    export type CornerShapeValue = string;

    /**
     * [`<custom-ident>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/custom-ident)
     */
    export type CustomIdent = string;

    /**
     * [`<dashed-function>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/dashed-function)
     */
    export type DashedFunction = string;

    /**
     * [`<dashed-ident>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/dashed-ident)
     */
    export type DashedIdent = string;

    /**
     * [`<dimension>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/dimension)
     */
    export type Dimension = string;

    /**
     * [`<display-box>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/display-box)
     */
    export type DisplayBox = string;

    /**
     * [`<display-inside>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/display-inside)
     */
    export type DisplayInside = string;

    /**
     * [`<display-internal>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/display-internal)
     */
    export type DisplayInternal = string;

    /**
     * [`<display-legacy>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/display-legacy)
     */
    export type DisplayLegacy = string;

    /**
     * [`<display-listitem>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/display-listitem)
     */
    export type DisplayListitem = string;

    /**
     * [`<display-outside>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/display-outside)
     */
    export type DisplayOutside = string;

    /**
     * [`<easing-function>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/easing-function)
     */
    export type EasingFunction = string;

    /**
     * [`<filter-function>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/filter-function)
     */
    export type FilterFunction = string;

    /**
     * [`<flex>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/flex)
     */
    export type Flex = string;

    /**
     * [`<frequency>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/frequency)
     */
    export type Frequency = string;

    /**
     * [`<frequency-percentage>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/frequency-percentage)
     */
    export type FrequencyPercentage = string;

    /**
     * [`<generic-family>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/generic-family)
     */
    export type GenericFamily = string;

    /**
     * [`<gradient>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/gradient)
     */
    export type Gradient = string;

    /**
     * [`<hex-color>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/hex-color)
     */
    export type HexColor = string;

    /**
     * [`<hue>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/hue)
     */
    export type Hue = string;

    /**
     * [`<hue-interpolation-method>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/hue-interpolation-method)
     */
    export type HueInterpolationMethod = string;

    /**
     * [`<ident>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/ident)
     */
    export type Ident = string;

    /**
     * [`<image>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/image)
     */
    export type Image = string;

    /**
     * [`<integer>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/integer)
     */
    export type Integer = string;

    /**
     * [`<length>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/length)
     */
    export type Length = string;

    /**
     * [`<length-percentage>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/length-percentage)
     */
    export type LengthPercentage = string;

    /**
     * [`<line-style>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/line-style)
     */
    export type LineStyle = string;

    /**
     * [`<named-color>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/named-color)
     */
    export type NamedColor = string;

    /**
     * [`<number>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/number)
     */
    export type Number = string;

    /**
     * [`<overflow>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/overflow)
     */
    export type Overflow = string;

    /**
     * [`<overflow-position>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/overflow-position)
     */
    export type OverflowPosition = string;

    /**
     * [`<percentage>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/percentage)
     */
    export type Percentage = string;

    /**
     * [`<position>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/position)
     */
    export type Position = string;

    /**
     * [`<position-area>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/position-area_value)
     */
    export type PositionArea = string;

    /**
     * [`<ratio>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/ratio)
     */
    export type Ratio = string;

    /**
     * [`<relative-size>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/relative-size)
     */
    export type RelativeSize = string;

    /**
     * [`<resolution>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/resolution)
     */
    export type Resolution = string;

    /**
     * [`<self-position>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/self-position)
     */
    export type SelfPosition = string;

    /**
     * [`<shape>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/shape)
     */
    export type Shape = string;

    /**
     * [`<string>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/string)
     */
    export type String = string;

    /**
     * [`<system-color>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/system-color)
     */
    export type SystemColor = string;

    /**
     * [`<text-edge>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/text-edge)
     */
    export type TextEdge = string;

    /**
     * [`<time>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/time)
     */
    export type Time = string;

    /**
     * [`<timeline-range-name>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/timeline-range-name)
     */
    export type TimelineRangeName = string;

    /**
     * [`<time-percentage>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/time-percentage)
     */
    export type TimePercentage = string;

    /**
     * [`<transform-function>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/transform-function)
     */
    export type TransformFunction = string;

    /**
     * [`<url>`](https://developer.mozilla.org/docs/Web/CSS/Reference/Values/url_value)
     */
    export type Url = string;
  }
}

export {};
