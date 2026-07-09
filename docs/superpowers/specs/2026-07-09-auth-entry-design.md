# Trily 登录前入口页设计

## 背景

当前认证流程由 `AppCoordinator` 创建 `AuthFlowController`，`AuthFlowController` 默认直接展示 `LoginViewController`。用户提供的新设计要求：App 未登录时先展示一个登录前初始 controller，点击 `Login by email` 后才进入现有 `LoginViewController`。

## 目标

- 新增登录前入口页作为认证流程第一屏。
- `Login by email` 进入现有 `LoginViewController`。
- `I'm new` 和底部 `Sign up` 进入现有 `RegisterViewController`。
- 保留现有登录、注册、忘记密码、资料设置、进入主界面的业务流程。
- 页面视觉尽量贴近参考图：白底、顶部 logo、右上 EULA、底部协议勾选、紫色和粉色圆角按钮。
- UI 使用 UIKit 纯代码实现，新增和触碰到的约束使用 SnapKit。

## 非目标

- 本次不接入真实 EULA、User Agreement 或 Privacy Policy 页面。
- 本次不实现第三方登录、邮箱验证码或真实网络请求。
- 本次不改主界面、自定义 TabBar、Core Data 数据结构或登录校验规则。

## 架构

新增 `AuthEntryViewController`，由 `AuthFlowController` 创建并设为认证流程 root。`AuthEntryViewController` 只负责展示登录前入口和分发用户意图，不持有 `AuthService`，不执行认证逻辑。

`AuthFlowController` 增加 `makeAuthEntryViewController()`，并将原来的默认 root 从 `makeLoginViewController()` 改为 `makeAuthEntryViewController()`。入口页通过闭包通知容器：

- `onLogin`：push `LoginViewController`
- `onRegister`：push `RegisterViewController`

现有 `LoginViewController` 仍负责账号密码登录、游客登录、忘记密码入口和登录成功回调。现有 `RegisterViewController` 仍负责注册并进入个人资料设置。

## 页面行为

入口页默认协议为已勾选，以匹配参考图。底部勾选图标可点击切换状态。点击 `Login by email`、`I'm new` 或 `Sign up` 时，如果协议未勾选，显示弹窗提示用户先同意协议；如果已勾选，则进入对应页面。

右上 `EULA`、底部 `User Agreement` 和 `Privacy Policy` 首版使用本地提示弹窗承接，提示正式协议页面将在后续接入。这样可以保留可点击反馈，同时避免本次引入未定义的协议内容与路由。

## UI

入口页使用 `UIViewController` + UIKit 纯代码。根视图为白色背景。顶部区域包含左侧 logo 和右侧 `EULA` 文本按钮；logo 优先使用已有 asset 中的 `cos/image`，如资源不适配则使用轻量绘制的圆角渐变背景和头像符号作为 fallback。

主操作区靠近屏幕下半部，两个固定高度按钮居中排列：

- `Login by email`：紫色背景，黑色粗体文字。
- `I'm new`：粉色背景，黑色粗体文字。

按钮下方展示 `Don't have an account? Sign up`，其中 `Sign up` 可点击进入注册页。

底部协议区贴近 safe area bottom，包含圆形勾选按钮和多行协议文本。协议链接使用下划线样式表达可点击。

## 依赖

项目约定要求所有 Auto Layout 约束使用 SnapKit。当前工程尚未接入 SnapKit，因此实现前需要通过 Swift Package Manager 将 SnapKit 添加到 `Trily` target。接入后，本次新增页面和触碰到的 `AuthFlowController` 约束均使用 SnapKit。

## 错误处理

入口页没有网络或持久化操作。唯一可失败的用户路径是未勾选协议时尝试继续，此时用已有 `showAlert(title:message:)` 展示提示。

## 验证

当前没有测试 target。实现后至少运行：

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

如果 Swift Package 解析或构建因本机网络、Xcode 配置或签名环境失败，最终说明需要记录具体命令和错误。
