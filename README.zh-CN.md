# ShimmerReveal

一个分两个阶段的 SwiftUI 加载占位组件：先**描边**，轮廓沿圆角矩形自己画出来；再**闪光**，骨架面一直闪，直到你的数据准备好。

[English](README.md)

```swift
import ShimmerReveal

ShimmerReveal(cornerRadius: 16)
    .frame(height: 120)
```

1. **描边（tracing）**：一条带柔光的细线沿圆角矩形画一圈，只画一次。所有占位块的笔速相同，大的画得久，整屏看起来像同一支笔在画。
2. **闪光（shimmering）**：画好的线留下来当边框，半透明的骨架面在下面淡入，一道斜向高光循环扫过，直到你把它换成真实内容。

- **零依赖**，纯 SwiftUI。
- **不会把开场动画截断**：`ShimmerRevealGroup` 会同时等数据和描边，都完成后才淡入内容。
- **任何 view 加一行就能用**：`.shimmerReveal(isLoading:cornerRadius:)` 在加载时盖住这个 view，尺寸自动一致。
- **自动适配浅色/深色模式**，一个 modifier 就能给整个页面换样式。
- **开销低**：闪光是每个占位块一个由 render server 执行的循环动画，不会每帧重算 body。
- **无障碍友好**：遵循"减弱动态效果"，不干扰 VoiceOver。

## 系统要求

| | 最低版本 |
|---|---|
| iOS / iPadOS | 17 |
| macOS | 14 |
| tvOS | 17 |
| watchOS | 10 |
| visionOS | 1 |
| Swift tools | 6.0（Xcode 16 及以上） |

## 安装

### 在 Xcode 里添加

1. 菜单 **File > Add Package Dependencies…**
2. 粘贴 `https://github.com/lucifer662607004/ShimmerReveal-iOS.git`
3. 版本规则选 **Up to Next Major Version**，从 `1.0.0` 起
4. 把 **ShimmerReveal** 库加到你的 App target

### 在 Package.swift 里添加

```swift
dependencies: [
    .package(url: "https://github.com/lucifer662607004/ShimmerReveal-iOS.git", from: "1.0.0"),
],
targets: [
    .target(
        name: "MyFeature",
        dependencies: [
            .product(name: "ShimmerReveal", package: "ShimmerReveal-iOS"),
        ]
    ),
]
```

## 用法

### 给任意 view 加占位

`.shimmerReveal(isLoading:cornerRadius:)` 可以加在任何 SwiftUI view 上。加载时它会隐藏这个 view，在上面画一个同样大小的占位；数据到了并且描完边后，再淡入真实内容：

```swift
ProfileCard(profile: profile ?? .placeholder)
    .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)

Text(user?.name ?? "占位名字")
    .shimmerReveal(isLoading: user == nil, cornerRadius: 8)
    .transformShimmerRevealStyle { $0.glowRadius = 0 }   // 样式 modifier 写在它后面
```

- **加载时 view 要有尺寸**：给它示例数据或 `frame`。空的 `Text` 没有可描的边。
- **被盖住时 view 已经存在**，所以它的 `task` 和 `onAppear` 会执行。
- **出现时就已加载完的 view 会直接显示**，不播开场动画。列表滚动回来的行不会重播。
- **轮廓只能是圆角矩形**：圆角设为高度的一半就是胶囊或圆形，不支持其他形状。

两种方式怎么选：

| | `.shimmerReveal(isLoading:cornerRadius:)` | `ShimmerRevealGroup` |
|---|---|---|
| 适合 | 单个 view，或几个各自加载的 view | 整个页面或一个区块 |
| 占位 | 一个，和 view 一样大 | 自己搭任意布局 |
| 真实内容 | 一开始就存在，只是隐藏 | 要显示时才创建 |
| 出现时已加载完 | 直接显示 | 先播完开场动画 |
| 多个占位 | 各自切换 | 一起切换 |

### 单个占位块

`ShimmerReveal` 会撑满给它的空间，所以用 `frame` 给它和真实内容一样的尺寸：

```swift
ShimmerReveal(cornerRadius: 9)
    .frame(width: 200, height: 18)      // 一行文字

ShimmerReveal(cornerRadius: 20)
    .frame(height: 220)                 // 一张卡片

ShimmerReveal(cornerRadius: 28)
    .frame(width: 56, height: 56)       // 圆形头像
```

### 在骨架面上画细节

传一个 view builder，可以在骨架面上画头像、文字条之类的细节。细节随骨架面一起淡入，高光也会扫过它：

```swift
ShimmerReveal(cornerRadius: 16) {
    HStack(spacing: 14) {
        Circle().fill(.secondary.opacity(0.25)).frame(width: 44, height: 44)
        VStack(alignment: .leading, spacing: 8) {
            Capsule().fill(.secondary.opacity(0.25)).frame(height: 12)
            Capsule().fill(.secondary.opacity(0.25)).frame(width: 120, height: 10)
        }
        Spacer(minLength: 0)
    }
    .padding(.horizontal, 16)
}
.frame(height: 72)
```

### 切换到真实内容

`ShimmerRevealGroup` 会一直显示占位，直到**数据已加载**并且**里面每个 `ShimmerReveal` 都描完边**，然后淡入内容：

```swift
struct FeedScreen: View {
    @State private var items: [Item] = []

    var body: some View {
        ScrollView {
            ShimmerRevealGroup(isLoaded: !items.isEmpty) {
                FeedList(items: items)
            } placeholder: {
                VStack(alignment: .leading, spacing: 24) {
                    ShimmerReveal(cornerRadius: 24).frame(height: 220)
                    ShimmerReveal(cornerRadius: 10).frame(width: 140, height: 20)
                    ForEach(0..<4, id: \.self) { _ in
                        ShimmerReveal(cornerRadius: 18).frame(height: 72)
                    }
                }
            }
            .padding(20)
        }
        .task { items = await loadItems() }
    }
}
```

| 数据到达的时机 | 效果 |
|---|---|
| 瞬间（命中缓存） | 描边照样完整播放；画完的占位只保留轮廓、不进入闪光，然后淡出换成内容。 |
| 描边途中 | 同上：最后一个占位描完边时内容出现。 |
| 描边结束后 | 占位一直闪光，数据到了再淡出。 |
| `isLoaded` 又变回 `false` | 出现一组新的占位，开场动画重新播放。 |

可以自定义切换动画：

```swift
ShimmerRevealGroup(
    isLoaded: model.isReady,
    alignment: .topLeading,
    transition: .opacity.combined(with: .scale(scale: 0.98)),
    animation: .smooth(duration: 0.6)
) { Content() } placeholder: { Skeleton() }
```

### 自己控制切换

需要完全自己控制时，用 `tracingComplete` binding，它在该占位描完边时变成 `true`。最大的占位最后画完，所以只绑它就够了：

```swift
@State private var items: [Item] = []
@State private var traced = false

var body: some View {
    Group {
        if !items.isEmpty && traced {
            FeedList(items: items)
        } else {
            ShimmerReveal(
                cornerRadius: 24,
                isShimmerEnabled: items.isEmpty,   // 数据到了就只保留轮廓
                tracingComplete: $traced
            )
            .frame(height: 220)
        }
    }
    .animation(.easeInOut(duration: 0.45), value: traced)
    .animation(.easeInOut(duration: 0.45), value: items.isEmpty)
    .task { items = await loadItems() }
}
```

### 样式

不设置时，浅色模式用 `ShimmerRevealStyle.light`，深色模式用 `.dark`。每个 modifier 都作用于它所在视图里的所有占位，离占位最近的那个生效。

```swift
// 只改几个属性，保留浅色/深色自动切换。可以叠加调用。
SkeletonPage()
    .transformShimmerRevealStyle { $0.traceSpeed = 1900 }

// 固定一个样式，不随系统外观变化。
SpaceGallery()
    .shimmerRevealStyle(.dark)

// 自定义一对浅色/深色样式。
SkeletonPage()
    .shimmerRevealStyle(light: .light, dark: brandDark)

// 从预设出发做自己的样式。
var brand = ShimmerRevealStyle.dark
brand.traceColor = .cyan
brand.highlightColor = .cyan
brand.surfaceColor = .cyan.opacity(0.06)
```

## API

### `ShimmerReveal`

```swift
ShimmerReveal(
    cornerRadius: CGFloat,
    isShimmerEnabled: Bool = true,
    tracingComplete: Binding<Bool> = .constant(false),
    content: () -> Content = { EmptyView() }
)
```

| 参数 | 说明 |
|---|---|
| `cornerRadius` | 轮廓和骨架面的圆角。圆形就传边长的一半。 |
| `isShimmerEnabled` | 描完边后是否淡入骨架面和高光。数据到了就传 `false`，占位只保留轮廓直到被移除。描边途中可以改，以描边结束时的值为准。在 `ShimmerRevealGroup` 里会自动处理。 |
| `tracingComplete` | 描完边时设为 `true`，之后不会再变回 `false`。 |
| `content` | 可选，画在骨架面上的细节。 |

### `ShimmerRevealGroup`

```swift
ShimmerRevealGroup(
    isLoaded: Bool,
    alignment: Alignment = .top,
    transition: AnyTransition = .opacity,
    animation: Animation? = .easeInOut(duration: 0.45),
    content: () -> Content,
    placeholder: () -> Placeholder
)
```

### `shimmerReveal(isLoading:cornerRadius:animation:)`

```swift
func shimmerReveal(
    isLoading: Bool,
    cornerRadius: CGFloat,
    animation: Animation? = .easeInOut(duration: 0.45)
) -> some View
```

| 参数 | 说明 |
|---|---|
| `isLoading` | 这个 view 的数据是否还在加载。重新设为 `true` 会再播一次开场动画。 |
| `cornerRadius` | 占位的圆角，和 view 自己的圆角保持一致。 |
| `animation` | 切换动画，传 `nil` 则直接切换。 |

### `ShimmerRevealStyle`

| 属性 | 深色默认值 | 作用 |
|---|---|---|
| `traceSpeed` | `800` | 笔速，单位点/秒。边越长画得越久。 |
| `minimumTraceDuration` | `0.4` | 描边的最短时长（秒），保证小块也看得见。 |
| `lineWidth` | `1` | 轮廓线宽。 |
| `traceColor` | `.white` | 轮廓颜色，闪光阶段继续当边框。 |
| `traceOpacity` | `0.5` | 轮廓不透明度。 |
| `glowRadius` | `5` | 轮廓后面柔光的模糊半径，`0` 关闭。 |
| `glowOpacity` | `0.6` | 柔光不透明度。 |
| `handoffDuration` | `0.35` | 描完边后骨架面淡入的时长（秒）。 |
| `surfaceColor` | `.white.opacity(0.08)` | 骨架面的填充色。 |
| `borderColor` | `.white.opacity(0.12)` | 轮廓下面那条细边框的颜色。 |
| `borderWidth` | `1` | 细边框宽度，`0` 不画。 |
| `highlightColor` | `.white` | 高光带颜色（以 `plusLighter` 混合）。 |
| `highlightOpacity` | `0.25` | 高光带中心的不透明度。 |
| `highlightAngle` | `.degrees(20)` | 高光带倾斜角度。 |
| `highlightWidth` | `0.5` | 高光带宽度，占占位宽度的比例。 |
| `shimmerDuration` | `1.4` | 高光扫一遍的秒数。 |

预设：`.dark`、`.light`。

### 样式 modifier

| Modifier | 说明 |
|---|---|
| `.shimmerRevealStyle(_:)` | 视图里所有占位都用这一个样式。 |
| `.shimmerRevealStyle(light:dark:)` | 浅色、深色各用一个样式。 |
| `.transformShimmerRevealStyle(_:)` | 在继承来的样式上改几个属性。 |

完整文档（含教程文章）在 DocC 里：Xcode 菜单 **Product > Build Documentation**。

## 行为说明

- **描边时长** = 边框长度 ÷ `traceSpeed`，但不少于 `minimumTraceDuration`。默认速度下 360 × 220 的卡片大约 1.4 秒。按页面上最大的占位来选速度，因为它最后画完。
- **减弱动态效果**开启时，跳过描边和闪光，直接显示静态的带边框骨架；仍然会上报描边完成，门控逻辑照常工作。
- **VoiceOver**：占位对无障碍隐藏，请在外层页面说明正在加载。
- **性能**：描边时最贵的是柔光（每帧做一次模糊）。占位很多时，只给最大的留柔光，其余设 `glowRadius = 0`。

## Demo

用 Xcode 27 及以上打开 `Demo/ShimmerRevealDemo.xcodeproj`，在 iOS、macOS 或 visionOS 上运行 **ShimmerRevealDemo** scheme。它和普通 App 一样，从上级目录引用这个 package。

- **Feed**：用 `ShimmerRevealGroup` 搭的真实页面，可以模拟不同网络延迟（瞬间、1 秒、3 秒、永不返回）。
- **Modifier**：把 `.shimmerReveal(isLoading:cornerRadius:)` 用在头像、文字、卡片和按钮上。
- **Playground**：每个样式属性都有滑块，并实时生成对应的代码。
- **Sizes**：不同尺寸的占位，用 `tracingComplete` 手动门控。

## 运行测试

```sh
swift test
```

## 许可证

MIT，见 [LICENSE](LICENSE)。
