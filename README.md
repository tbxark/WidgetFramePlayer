# WidgetFramePlayer

Play image sequences as animations in iOS widgets using only public APIs.

## Requirements

- iOS 17.0+
- Swift 5.9+ / Xcode 15+

## Installation

Add this repository as a Swift Package dependency of your widget extension target
and link the `WidgetFramePlayer` product.

## Usage

```swift
import SwiftUI
import WidgetFramePlayer
import WidgetKit

struct MyWidgetView: View {
    let entry: MyEntry

    var body: some View {
        FramePlayer(
            frames: entry.frames,
            epoch: entry.date.addingTimeInterval(-60),
            inset: 7
        ) {
            MyStaticBackground()
        }
    }
}
```

- `frames`: frames in playback order. Must be an even count of at least 2.
- `epoch`: a reference date in the past that aligns the animation phases.
- `inset`: vertical inset used when computing the square playback area.
- `background`: static background displayed behind the frames.

The animation loops every two seconds, so the frame rate is `frames.count / 2`
FPS (16 frames play at 8 FPS). When reduce motion or low luminance is active,
or the frame count is unsupported, the first frame is shown statically.

## Widget extension font setup

Add the bundled gate font to your widget extension's `Info.plist` so the widget
renderer can load it:

```xml
<key>UIAppFonts</key>
<array>
    <string>WidgetFramePlayer_WidgetFramePlayer.bundle/Custom-Regular.otf</string>
</array>
```

## Notes

- Keep frame count and resolution modest to stay within WidgetKit's view and
  memory budgets.
- The background should be static. Opaque patches are cached by background type
  and widget size.

## License

MIT
