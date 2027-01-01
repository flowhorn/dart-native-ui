import AppKit
import Observation
import SwiftUI

// Only the changing leaves read these properties. No rootView replacement
// and no animation clock. Dart supplies the exact inputs for each sample.
@MainActor @Observable private final class Model {
  var changed = false
  var level = 0.25
  var position = ScrollPosition(y: 0)
}

// Observe view evaluation and laid-out geometry separately. A write to the
// model alone must never pass verification.
@MainActor private final class Checks {
  var text = ""
  var slider = -1.0
  var meter = -1.0
  var lastFrame = CGRect.null

  func record(_ level: Double, forSlider: Bool) -> Double {
    if forSlider {
      slider = level
    } else {
      meter = level
    }
    return level
  }
}

private struct LabelColumn: View {
  let count: Int
  let model: Model
  let checks: Checks

  var body: some View {
    VStack(spacing: 0) {
      ForEach(0..<(count - 1), id: \.self) { i in
        Text(verbatim: "Row \(i)").frame(maxWidth: .infinity, alignment: .leading).frame(height: 24)
      }
      LastLabel(model: model, checks: checks, title: "Row \(count - 1)")
        .frame(maxWidth: .infinity, alignment: .leading).frame(height: 24)
        .onGeometryChange(for: CGRect.self) {
          $0.frame(in: .named("column"))
        } action: {
          checks.lastFrame = $0
        }
    }.coordinateSpace(name: "column").font(.system(size: 14)).lineLimit(1)
  }
}

private struct LastLabel: View {
  let model: Model
  let checks: Checks
  let title: String

  var body: some View {
    let value = model.changed ? "Changed" : title
    checks.text = value
    return Text(verbatim: value)
  }
}

private struct Status: View {
  let model: Model
  let checks: Checks

  var body: some View {
    let value = model.changed ? "Monitor balance · 75%" : "Balance · 25%"
    checks.text = value
    return Text(verbatim: value).fixedSize().frame(height: 32)
  }
}

private struct PairControl: View {
  let model: Model
  let checks: Checks
  let slider: Bool

  var body: some View {
    let value = checks.record(model.level, forSlider: slider)
    if slider {
      Slider(value: Binding(get: { value }, set: { model.level = $0 }))
    } else {
      ProgressView(value: value).progressViewStyle(.linear)
    }
  }
}

private struct Panel: View {
  let monitor: Bool
  let model: Model
  let checks: Checks
  private static let captions = ["Enabled", "Mute", "Volume", "Level", "Balance", "Meter"]
  private static let heights: [CGFloat] = [34, 28, 36, 8, 36, 8]

  @ViewBuilder private func control(_ i: Int) -> some View {
    switch i {
    case 0: Toggle("", isOn: .constant(true)).toggleStyle(.switch).labelsHidden().frame(width: 54)
    case 1:
      Toggle("", isOn: .constant(false)).toggleStyle(.checkbox).labelsHidden().frame(width: 28)
    case 4 where monitor, 5 where monitor:
      PairControl(model: model, checks: checks, slider: i == 4)
    case 2, 4: Slider(value: .constant(0.25))
    default: ProgressView(value: 0.25).progressViewStyle(.linear)
    }
  }

  var body: some View {
    GeometryReader { proxy in
      let width = proxy.size.width
      VStack(alignment: .leading, spacing: 8) {
        Text(monitor ? "Monitor" : "Output").font(.system(size: 18)).frame(height: 28)
        ForEach(0..<6) { i in
          HStack(spacing: 12) {
            Text(verbatim: Self.captions[i]).frame(
              width: width / 4, height: 24, alignment: .leading)
            let item = control(i).frame(
              width: i < 2 ? nil : width * 0.75 - 12, height: Self.heights[i])
            if monitor && i == 5 {
              item.onGeometryChange(for: CGRect.self) {
                $0.frame(in: .named("page"))
              } action: {
                checks.lastFrame = $0
              }
            } else {
              item
            }
          }.frame(width: width, height: 40, alignment: .leading)
        }
      }
    }.padding(16)
  }
}

private struct Gallery: View {
  let model: Model
  let checks: Checks
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Controls").font(.system(size: 22)).frame(height: 40)
      GeometryReader { proxy in
        let stacked = proxy.size.width + 48 < 840
        let layout =
          stacked ? AnyLayout(VStackLayout(spacing: 24)) : AnyLayout(HStackLayout(spacing: 24))
        layout {
          Panel(monitor: false, model: model, checks: checks)
          Panel(monitor: true, model: model, checks: checks)
        }
      }
      Status(model: model, checks: checks)
    }.padding(24).font(.system(size: 14)).lineLimit(1).coordinateSpace(name: "page")
  }
}

private struct ScrollingGallery: View {
  @Bindable var model: Model
  let checks: Checks
  let height: Double

  var body: some View {
    ScrollView(.vertical) {
      Gallery(model: model, checks: checks).frame(height: height)
    }
    .scrollIndicators(.hidden)
    .scrollPosition($model.position)
  }
}

@MainActor private final class Fixture {
  let model = Model()
  let checks = Checks()
  let host: NSView
  var window: NSWindow?

  init(rows: Int, width: Double, viewport: Double, height: Double) {
    if rows > 0 {
      host = Self.makeHost(LabelColumn(count: rows, model: model, checks: checks))
    } else if viewport > 0 {
      host = Self.makeHost(ScrollingGallery(model: model, checks: checks, height: height))
      // SwiftUI applies programmatic scroll positions only in a window.
      window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: width, height: viewport), styleMask: .borderless,
        backing: .buffered, defer: false)
      window?.contentView = host
    } else {
      host = Self.makeHost(Gallery(model: model, checks: checks))
    }
  }

  static func makeHost<V: View>(_ root: V) -> NSView {
    let view = NSHostingView(rootView: root)
    view.sizingOptions = []
    return view
  }
}

@MainActor private func scroller(in view: NSView) -> NSScrollView? {
  if let scroll = view as? NSScrollView { return scroll }
  for child in view.subviews {
    if let scroll = scroller(in: child) { return scroll }
  }
  return nil
}

@MainActor private var fixture: Fixture?

@MainActor @_cdecl("clearSwiftUI")
public func clearSwiftUI() {
  fixture = nil
}

// The AppKit runner enters on the main thread. The FFI boundary, verification
// and teardown are outside the timer, as for the Objective-C baseline.
@MainActor @_cdecl("measureSwiftUI")
public func measureSwiftUI(
  _ rows: Int32, _ width: Double, _ height: Double, _ level: Double,
  _ changed: Bool, _ viewport: Double, _ offset: Double
) -> Double {
  autoreleasepool {
    let size = CGSize(width: width, height: viewport > 0 ? viewport : height)
    let start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
    if fixture == nil {
      fixture = Fixture(rows: Int(rows), width: width, viewport: viewport, height: height)
    }
    let scene = fixture!
    if scene.host.frame.size != size { scene.host.setFrameSize(size) }
    if scene.model.level != level { scene.model.level = level }
    if scene.model.changed != changed { scene.model.changed = changed }
    if viewport > 0 { scene.model.position.scrollTo(y: offset) }
    scene.host.layoutSubtreeIfNeeded()

    let elapsed = Double(clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start) / 1000
    let result = scene.checks
    guard scene.host.bounds.size == size else { return -1 }
    if rows > 0 {
      guard result.text == (changed ? "Changed" : "Row \(rows - 1)"),
        result.lastFrame == CGRect(x: 0, y: height - 24, width: width, height: 24)
      else { return -2 }
    } else {
      let stacked = width < 840
      let panelWidth = stacked ? width - 48 : (width - 72) / 2
      // Verify the final meter frame, including the 25% caption and panel breakpoint.
      let rowWidth = panelWidth - 32
      let expected = CGRect(
        x: (stacked ? 24 : 48 + panelWidth) + 16 + rowWidth / 4 + 12,
        y: (stacked ? 452 : 80) + 52 + 5 * 48 + 16,
        width: rowWidth * 0.75 - 12, height: 8)
      guard result.lastFrame == expected else {
        print("SwiftUI meter", result.lastFrame, expected)
        return -3
      }
      guard result.slider == level && result.meter == level else { return -4 }
      guard result.text == (changed ? "Monitor balance · 75%" : "Balance · 25%") else { return -5 }
      if viewport > 0 {
        guard let visible = scroller(in: scene.host)?.documentVisibleRect,
          visible.origin.y == offset, visible.height == viewport
        else {
          print("SwiftUI offset", scroller(in: scene.host)?.documentVisibleRect as Any, offset)
          return -6
        }
      }
    }
    return elapsed
  }
}

#if DISPLAY_BENCHMARK
  // The standalone Swift executable drives SwiftUI through normal run-loop
  // transactions. No Dart, FFI driver or forced layout in this path.
  @MainActor private final class Canvas: NSView {
    override var isFlipped: Bool { true }
  }

  @main @MainActor private enum DisplayApp {
    static let canvas = Canvas()
    static var model = Model()
    static var host: NSView!

    static func main() {
      let app = NSApplication.shared
      app.setActivationPolicy(.regular)
      let window = NSWindow(
        contentRect: CGRect(x: 0, y: 0, width: 1288, height: 500), styleMask: .titled,
        backing: .buffered, defer: false)
      window.contentView = canvas
      runDisplay(canvas) { phase, index in
        MainActor.assumeIsolated {
          DisplayApp.change(phase, Int(index))
        }
      }
      app.run()
    }

    static func change(_ phase: Int32, _ i: Int) {
      if i < 0 {
        model = Model()
        if phase == 1 {
          host = Fixture.makeHost(ScrollingGallery(model: model, checks: Checks(), height: 872))
          host.setFrameSize(CGSize(width: 620, height: 400))
        } else {
          host = Fixture.makeHost(Gallery(model: model, checks: Checks()))
          host.setFrameSize(CGSize(width: 1032, height: 500))
        }
        canvas.subviews = [host]
      } else if phase == 0 {
        let t = 64 - abs(i % 128 - 64)
        host.setFrameSize(CGSize(width: 1032 + 4 * t, height: 500))
        model.level = 0.25 + Double(t) / 128
      } else if phase == 1 {
        model.position.scrollTo(y: CGFloat(4 * (118 - abs(i % 236 - 118))))
      } else {
        model.changed = i.isMultiple(of: 2)
        model.level = model.changed ? 0.75 : 0.25
      }
    }
  }
#endif
