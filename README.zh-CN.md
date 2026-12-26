# Debug Dock

[English](README.md) · **简体中文** · [官网](https://ultimatevegance.github.io/flutter_debug_dock/zh/) · [主包](https://pub.dev/packages/flutter_debug_dock) · [Dio](https://pub.dev/packages/flutter_debug_dock_dio) · [Bloc 与 Cubit](https://pub.dev/packages/flutter_debug_dock_bloc) · [Riverpod](https://pub.dev/packages/flutter_debug_dock_riverpod) · [体验示例](example)

**在 Flutter 应用里，直接查看刚才发生了什么。**

结算页只显示「提交失败」，接口到底返回了什么？点开屏幕边缘的悬浮条，在 **Network** 里找到刚才的请求，就能看到状态码、耗时和服务端返回的 JSON。收起面板，继续操作，页面还停在刚才的位置。

| 随时打开工具 | 找到失败的请求 | 直接点选组件 |
| :--: | :--: | :--: |
| ![应用上方的调试面板](packages/flutter_debug_dock/screenshots/dock.png) | ![成功、慢速与失败的请求](packages/flutter_debug_dock/screenshots/network.png) | ![在原页面查看组件边界](packages/flutter_debug_dock/screenshots/inspector.png) |

## 在真机上排查问题

- **接口为什么失败？** 按状态筛选请求，在请求和响应的 JSON 中搜索键或值，复制经过过滤的 cURL。使用 Dio 时，还能通过原客户端重发符合条件的请求。
- **哪一步改了页面状态？** 在状态检查器里按事件、框架或实例查找记录，展开对比 Bloc、Cubit 和 Riverpod 更新前后的字段。
- **刚才报了什么错？** 在 Console 里按级别、标签或关键字找日志，展开异常堆栈。悬浮条上的角标会提示新错误。
- **页面和设计稿差了几像素？** 点选组件查看尺寸，固定参照物量间距，用取色器读取屏幕颜色，或者打开网格检查对齐。
- **滑动为什么卡顿？** 在 Performance 里对照 UI 线程与光栅化耗时，暂停曲线查看慢帧和内存占用。
- **怎样复现另一个环境的问题？** 接入自己的环境配置、存储适配器和快捷操作，在应用内切换环境、修改测试数据。也可以跟踪平台通道调用。

## 先试一次

示例里的请求都在本地模拟。点击 **POST 500 Error**，再打开 **Open Dock → Network → /api/v1/checkout → Response**。你会看到 `PAYMENT_GATEWAY_TIMEOUT`，以及服务端返回的 `retryable: true`。

搜索 `timeout`，点击高亮的值即可复制完整错误码。用上下箭头跳转到其他匹配项，清空搜索会恢复之前的展开和折叠状态。长按字段（桌面端右键）可以复制键、值或路径，例如 `items[0].id`。「复制原文」仍会复制整段经过过滤的预览。

想用中文体验，点示例首页右上角的地球图标，选择 **简体中文**。示例会同步切换页面和调试面板的语言，刚才的请求和日志仍然保留。

```sh
git clone https://github.com/ultimatevegance/flutter_debug_dock.git
cd flutter_debug_dock
flutter pub get
cd example
flutter run
```

## 用状态检查器看一次结算失败

向下滚动到「状态变化」，依次用 Riverpod 加购、用 Cubit 切换优惠券，再用 Bloc 结算。打开「状态检查器」，刚才的操作会出现在同一条时间线上。

| 找到触发状态变化的事件 | 只看发生变化的字段 |
| :--: | :--: |
| <img src="example/screenshots/state-zh.png" width="290" alt="三个框架的状态时间线"> | <img src="example/screenshots/checkout-zh.png" width="290" alt="结算失败时变化的两个字段"> |

- 打开 `cartProvider`，可以看到第二件商品让小计达到免运门槛，`shipping.feeCents` 从 499 变成 0。
- 打开 `PlaceOrder` 对应的 `submitting → failed` 记录，点「只看变化」。商品数量和优惠券保持不变，变化的是 `status` 和 `errorCode`。

## 接入自己的应用

```sh
flutter pub add flutter_debug_dock
```

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';

// 保留原来的 MyApp 和路由配置。
void main() => runApp(const DebugKit(child: MyApp()));
```

`DebugKit` 默认只在 Debug 模式启用。它会记录启用后新建的 `dart:io` HTTP 客户端流量。日志可以用 `debugPrint` 输出，也可以通过 `DebugKit.log('提交订单', tag: 'Checkout')` 添加标签。

### 接入状态管理

按项目需要选择扩展。主包不依赖状态管理框架，两种扩展也可以同时使用。

| 框架 | 扩展 | 接入位置 |
| --- | --- | --- |
| Bloc / Cubit | [`flutter_debug_dock_bloc`](packages/flutter_debug_dock_bloc/README.md) | 创建第一个 Bloc 或 Cubit 前调用 `DebugKitBlocObserver.install()`，保留已有观察器。 |
| Riverpod 3 | [`flutter_debug_dock_riverpod`](packages/flutter_debug_dock_riverpod/README.md) | 给根 `ProviderScope` 的 `observers` 添加 `DebugKitRiverpodObserver()`。 |

时间线默认在内存中保留最近 200 条记录，可以按事件搜索、单独查看某个实例、筛选错误、暂停采集和复制单条 JSON。默认只记录名称、类型、时间和生命周期等信息。需要比较业务数据时，用 `StateCollector(snapshot: ...)` 明确选择允许展示的字段，再将同一个采集器传给观察器和控制器。可参考[字段选择示例](example/lib/state_playground.dart)和[初始化代码](example/lib/main.dart)。

### 选择面板语言

面板默认使用英文。点击工具列表右上角的地球图标，可切换到简体中文、繁體中文、日本語、Français、Deutsch、Español、한국어 或 Português。切换只影响调试面板，宿主应用的语言保持不变。工具名可以用当前语言或英文搜索，日志、接口数据和自定义标签保留原文。

```dart
// 启动时使用简体中文。
void main() => runApp(const DebugKit(locale: Locale('zh'), child: MyApp()));

// 运行中切到法语。
void switchToFrench() => DebugKit.I.setLocale(const Locale('fr'));
```

`zh` 默认使用简体，`zh-TW`、`zh-HK`、`zh-MO` 使用繁体。也可以用 `Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')` 明确指定繁体。未支持的语言回退到英文。手动选择在本次会话中生效，应用可自行保存偏好并在启动时传入 `locale`。

### 使用 Dio

```sh
flutter pub add dio flutter_debug_dock_dio
```

```dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_dio/flutter_debug_dock_dio.dart';

final dio = Dio();

void main() {
  if (kDebugMode) {
    dio.interceptors.add(DebugKitDioInterceptor(dio: dio));
  }
  runApp(const DebugKit(enableHttpOverrides: false, child: MyApp()));
}
```

把拦截器加到业务正在使用的 Dio 实例上。关闭全局 HTTP 采集可以避免同一请求出现两次。只想查看请求时，使用 `DebugKitDioInterceptor()` 即可。[了解 Dio 接入和重放条件](packages/flutter_debug_dock_dio/README.md)

## 适用范围与数据

支持 Flutter 3.47 及以上版本、Dart 3.13 及以上的原生移动和桌面应用。当前依赖 `dart:io`，暂不支持 Web。工具图标需要应用在 `pubspec.yaml` 的 `flutter` 配置里开启 `uses-material-design: true`。

调试记录保存在进程内存中。网络预览会遮盖常见的认证头、Cookie 和敏感字段。日志、业务自定义字段、文件和截图仍可能含有隐私信息，分享前请检查。重放会真实发送请求，修改存储也会影响当前应用，请使用测试环境和测试账号。

[完整接入示例](example/lib/main.dart) · [开发与验证](CONTRIBUTING.md) · [MIT 许可证](LICENSE)
