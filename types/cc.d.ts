/**
 * Minimal Cocos Creator 3.8.8 engine declarations for `npm run check:types`.
 *
 * The engine ships its own `cc` declarations with the editor (generated into the
 * git-ignored `temp/declarations/` directory), so a clean checkout used to fail
 * with `Cannot find module 'cc'` even after the base tsconfig was vendored.
 * This file declares only the members this project actually uses, so the strict
 * type check can run without a local Creator install.
 *
 * It is intentionally narrower than the real engine API: it is a compile-time
 * shim, not a replacement for the editor's declarations. If a new engine API is
 * adopted, add it here (typed as precisely as is practical) or regenerate this
 * file from `temp/declarations/` on a machine that has Creator installed.
 */
declare module 'cc' {
  export type Constructor<T> = new (...args: any[]) => T;

  export namespace _decorator {
    function ccclass(name?: string): ClassDecorator;
    function property(options?: unknown): PropertyDecorator;
  }

  export class Vec3 {
    x: number;
    y: number;
    z: number;
    constructor(x?: number, y?: number, z?: number);
    set(x?: number, y?: number, z?: number): Vec3;
  }

  export class Size {
    width: number;
    height: number;
    constructor(width?: number, height?: number);
  }

  export class Color {
    r: number;
    g: number;
    b: number;
    a: number;
    constructor(r?: number, g?: number, b?: number, a?: number);
    static WHITE: Color;
    static BLACK: Color;
    static fromHEX(out: Color, hex: string): Color;
  }

  export class Node {
    constructor(name?: string);
    name: string;
    layer: number;
    parent: Node | null;
    readonly children: Node[];
    readonly isValid: boolean;
    readonly position: Vec3;
    readonly worldPosition: Vec3;
    addChild(child: Node): void;
    removeFromParent(): void;
    setParent(parent: Node | null): void;
    destroy(): boolean;
    setPosition(x: number, y: number, z?: number): void;
    setScale(x: number, y: number, z?: number): void;
    getComponent<T>(ctor: Constructor<T>): T | null;
    addComponent<T>(ctor: Constructor<T>): T;
    getChildByName(name: string): Node | null;
    on(type: string, callback: (...args: any[]) => void, target?: unknown): void;
    off(type: string, callback?: (...args: any[]) => void, target?: unknown): void;
    static EventType: {
      TOUCH_START: string;
      TOUCH_MOVE: string;
      TOUCH_END: string;
      TOUCH_CANCEL: string;
      MOUSE_DOWN: string;
      MOUSE_UP: string;
      MOUSE_MOVE: string;
    };
  }

  export class Component {
    readonly node: Node;
    readonly isValid: boolean;
    enabled: boolean;
    scheduleOnce(callback: (dt?: number) => void, delay?: number): void;
    schedule(callback: (dt?: number) => void, interval?: number, repeat?: number, delay?: number): void;
    unscheduleAllCallbacks(): void;
    getComponent<T>(ctor: Constructor<T>): T | null;
  }

  export class UITransform {
    contentSize: Size;
    anchorX: number;
    anchorY: number;
    setContentSize(width: number, height: number): void;
    setAnchorPoint(x: number, y: number): void;
  }

  export class Graphics {
    fillColor: Color;
    strokeColor: Color;
    lineWidth: number;
    rect(x: number, y: number, width: number, height: number): void;
    roundRect(x: number, y: number, width: number, height: number, radius?: number): void;
    circle(cx: number, cy: number, radius: number): void;
    ellipse(cx: number, cy: number, rx: number, ry: number): void;
    moveTo(x: number, y: number): void;
    lineTo(x: number, y: number): void;
    close(): void;
    fill(): void;
    stroke(): void;
    clear(): void;
  }

  export class Label {
    string: string;
    fontSize: number;
    lineHeight: number;
    color: Color;
    isBold: boolean;
    enableWrapText: boolean;
    horizontalAlign: number;
    verticalAlign: number;
    overflow: number;
    static HorizontalAlign: { LEFT: number; CENTER: number; RIGHT: number };
    static VerticalAlign: { TOP: number; CENTER: number; BOTTOM: number };
    static Overflow: { NONE: number; CLAMP: number; SHRINK: number; RESIZE_HEIGHT: number };
  }

  export class EditBox {
    string: string;
    textLabel: Label | null;
    maxLength: number;
    inputMode: number;
    returnType: number;
    static InputMode: { ANY: number; SINGLE_LINE: number; NUMERIC: number; DECIMAL: number };
    static KeyboardReturnType: { DEFAULT: number; DONE: number; SEND: number; GO: number };
  }

  export class SpriteFrame {
    readonly originalSize: Size;
    insetLeft: number;
    insetTop: number;
    insetRight: number;
    insetBottom: number;
  }

  export class Sprite {
    spriteFrame: SpriteFrame | null;
    sizeMode: number;
    type: number;
    trim: boolean;
    color: Color;
    readonly node: Node;
    static SizeMode: { CUSTOM: number; TRIMMED: number; RAW: number };
    static Type: { SIMPLE: number; SLICED: number; TILED: number; FILLED: number };
  }

  export class Mask {
    type: number;
    static Type: { GRAPHICS_RECT: number; GRAPHICS_ELLIPSE: number; SPRITE_STENCIL: number };
  }

  export class Camera {
    projection: number;
    orthoHeight: number;
    near: number;
    far: number;
    visibility: number;
    clearFlags: number;
    clearColor: Color;
    static ProjectionType: { ORTHO: number; PERSPECTIVE: number };
    static ClearFlag: { SOLID_COLOR: number; DEPTH_ONLY: number; DONT_CLEAR: number };
  }

  export class Canvas {
    cameraComponent: Camera | null;
  }

  export class EventTouch {
    propagationStopped: boolean;
    getUILocation(): { x: number; y: number };
    getLocation(): { x: number; y: number };
  }

  export class Game {
    static EVENT_HIDE: string;
    static EVENT_SHOW: string;
    static EVENT_LOW_MEMORY: string;
  }

  export class Director {
    static EVENT_AFTER_DRAW: string;
  }

  export const director: {
    once(type: string, callback: (...args: any[]) => void, target?: unknown): void;
    on(type: string, callback: (...args: any[]) => void, target?: unknown): void;
    off(type: string, callback?: (...args: any[]) => void, target?: unknown): void;
  };

  export const game: {
    on(type: string, callback: (...args: any[]) => void, target?: unknown): void;
    off(type: string, callback?: (...args: any[]) => void, target?: unknown): void;
    readonly container: HTMLElement | null;
    readonly canvas: HTMLCanvasElement | null;
  };

  export const sys: {
    isBrowser: boolean;
    isNative: boolean;
    localStorage: {
      getItem(key: string): string | null;
      setItem(key: string, value: string): void;
      removeItem(key: string): void;
    };
  };

  export const view: {
    setDesignResolutionSize(width: number, height: number, policy: number): void;
  };

  export const ResolutionPolicy: {
    SHOW_ALL: number;
    EXACT_FIT: number;
    NO_BORDER: number;
    FIXED_HEIGHT: number;
    FIXED_WIDTH: number;
  };

  export const Layers: {
    Enum: {
      DEFAULT: number;
      UI_2D: number;
      UI_3D: number;
    };
  };

  export const assetManager: {
    getBundle(name: string): any | null;
    loadBundle(name: string, callback: (error: Error | null, bundle: any) => void): void;
  };
}
