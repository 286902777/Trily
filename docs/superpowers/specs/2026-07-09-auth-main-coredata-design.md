# Trily 登录、主界面与 Core Data 设计

## 背景

Trily 当前是一个初始 UIKit iOS App，业务 UI 仍由 `Main.storyboard` 作为入口，源码主要集中在 `AppDelegate.swift`、`SceneDelegate.swift` 和空的 `ViewController.swift`。本次目标是在不引入第三方依赖的前提下，生成完整的登录、游客登录、注册、忘记密码、设置个人资料流程；登录成功后进入自定义主界面，底部包含首页、动态、消息列表、个人中心四个入口；同时使用 iOS 自带 Core Data 建立本地数据库实体。

## 目标

- 使用 UIKit 纯代码搭建所有业务 UI。
- 不使用 `UITabBarController` 作为业务主界面容器。
- 不使用 `UINavigationController` 作为业务导航容器。
- 移除业务入口对 `Main.storyboard` 的依赖，由 `SceneDelegate` 代码创建窗口和根控制器。
- 提供登录、游客登录、注册、忘记密码、设置个人资料的完整页面和流转。
- 登录成功后进入自定义主容器，底部自定义 TabBar 包含首页、动态、消息列表、个人中心。
- 使用 Core Data 创建主要数据库实体：用户、用户关系、动态、消息会话、消息。
- 游客权限本次不做限制，游客登录后可以直接进入主界面；后续再补权限控制。

## 非目标

- 本次不接入真实后端、短信、邮箱或第三方登录。
- 本次不做游客权限限制、内容发布权限、黑名单拦截等高级策略。
- 本次不新增第三方依赖管理工具。
- 本次不实现复杂图片上传、推送、实时聊天或网络同步。
- 本次不把系统 `UITabBarController` 或 `UINavigationController` 用于业务主流程。

## 架构

入口层由 `SceneDelegate` 创建 `UIWindow` 和 `AppCoordinator`。`AppCoordinator` 持有核心服务，负责根据登录、注册、资料设置等事件切换根页面。认证流程和主界面流程均通过自定义容器控制器完成，避免业务导航依赖系统导航控制器。

数据层使用 `CoreDataStack` 封装 `NSPersistentContainer`，Core Data 模型文件命名为 `TrilyDataModel.xcdatamodeld`。上层通过 `UserRepository`、`PostRepository`、`MessageRepository` 和 `AuthService` 访问数据，不让视图控制器直接操作 `NSManagedObjectContext`。

UI 层拆分为认证模块、资料模块、主界面模块和共享组件。认证模块提供登录、注册、忘记密码。资料模块提供设置个人资料。主界面模块使用 `MainContainerViewController` 管理四个子页面和自定义 `MainTabBarView`。共享组件提供 `AppNavigationBar`、按钮、输入框和布局工具。

## 页面与导航

启动后显示 `AuthFlowController`。它是自定义导航容器，内部维护一个 `UIViewController` 栈，提供 `setRoot(_:)`、`push(_:)`、`pop()`，并使用子控制器转场完成页面切换。该容器不继承也不包装 `UINavigationController`。

登录页提供账号输入、密码输入、登录按钮、游客登录按钮、注册入口、忘记密码入口。账号登录先做本地校验和 Core Data 用户查询；游客登录创建或复用游客用户并进入主界面。注册页完成账号、密码、确认密码输入，注册成功后进入设置个人资料。忘记密码页提供账号输入和本地提示，不连接外部服务。设置个人资料页提供昵称、简介等基础资料编辑，保存后进入主界面。

主界面使用 `MainContainerViewController`。它包含内容容器和 `MainTabBarView`，根据选中的 tab 添加、移除或切换四个子控制器。四个页面分别为 `HomeViewController`、`FeedViewController`、`MessageListViewController`、`ProfileViewController`。每个页面顶部使用自定义 `AppNavigationBar` 展示标题和必要按钮。

## 自定义 TabBar

`MainTabBarView` 使用四个按钮或自定义 item view 表达首页、动态、消息、个人中心。每个 item 包含 SF Symbols 图标和文字，维护普通、选中、禁用状态。消息入口预留未读数 badge。点击 item 后通过 delegate 或闭包通知 `MainContainerViewController` 切换当前子页面。

自定义 TabBar 使用 Auto Layout 固定高度，适配安全区底部。它只负责展示和交互，不创建或持有业务页面。选中状态由 `MainContainerViewController` 统一驱动，避免 UI 状态和页面状态不一致。

## 自定义导航

`AppNavigationBar` 是普通 `UIView`，负责标题、左侧返回按钮和右侧操作按钮。认证流程中返回按钮触发 `AuthFlowController.pop()`；主界面页面默认只显示标题，后续需要页面内二级跳转时可复用同一导航栏组件和轻量路由。

`AuthFlowController` 负责认证流程页面栈。主界面当前版本不提供跨 tab 的深层导航栈，只提供顶层四 tab 切换；后续如果需要页面内 push，可增加 `ContentStackController`，仍保持自定义容器实现。

## Core Data 模型

`UserEntity` 表示用户。

- `id: UUID`
- `account: String`
- `passwordHash: String`
- `displayName: String`
- `avatarName: String`
- `bio: String`
- `isGuest: Bool`
- `createdAt: Date`
- `updatedAt: Date`

`UserRelationEntity` 表示用户关系，覆盖关注、粉丝和拉黑。

- `id: UUID`
- `sourceUserID: UUID`
- `targetUserID: UUID`
- `type: String`，取值为 `follow`、`block`
- `createdAt: Date`

粉丝不单独建表，而是通过 `type == follow` 的反向查询得到。拉黑通过 `type == block` 查询。

`PostEntity` 表示动态。

- `id: UUID`
- `authorID: UUID`
- `content: String`
- `imageName: String`
- `likeCount: Int64`
- `commentCount: Int64`
- `createdAt: Date`
- `updatedAt: Date`

`MessageThreadEntity` 表示消息会话。

- `id: UUID`
- `participantAID: UUID`
- `participantBID: UUID`
- `lastMessageText: String`
- `unreadCount: Int64`
- `updatedAt: Date`

`MessageEntity` 表示单条消息。

- `id: UUID`
- `threadID: UUID`
- `senderID: UUID`
- `receiverID: UUID`
- `text: String`
- `isRead: Bool`
- `createdAt: Date`

首版实体之间使用 UUID 字段关联，降低模型生成和迁移复杂度。后续可按业务需要增加 Core Data relationship。

## 数据流

App 启动时 `AppCoordinator` 创建 `CoreDataStack`、repositories 和 services。登录页调用 `AuthService.login(account:password:)` 或 `AuthService.continueAsGuest()`。注册页调用 `AuthService.register(account:password:)`，成功后把用户传给设置资料页。设置资料页调用 `UserRepository.updateProfile(userID:displayName:bio:avatarName:)`，保存成功后 `AppCoordinator.showMain(user:)`。

主界面四个 tab 各自通过 repository 读取数据。首页展示欢迎信息和基础统计。动态页读取 `PostEntity` 列表。消息列表读取 `MessageThreadEntity` 列表。个人中心读取当前用户资料、关注数、粉丝数和拉黑数。

## 错误处理

输入校验在页面层完成基础提示：账号不能为空、密码不能为空、两次密码不一致、昵称不能为空。业务校验由 service 返回明确错误，例如账号不存在、密码错误、账号已注册。Core Data 保存失败时返回通用错误提示，并在调试日志中打印错误详情。

所有 UI 更新在主线程执行。Core Data 首版使用主 context 完成轻量读写，避免在初始工程里引入不必要的并发复杂度。后续数据量增加后再增加后台 context。

## 测试与验证

当前工程没有测试 target。本次实现时优先让数据和认证逻辑保持独立，以便后续添加 XCTest。完成后至少运行：

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

当前本机 `xcodebuild` 可能因为 `xcode-select` 指向 CommandLineTools 而无法运行完整构建。如果仍出现该问题，最终说明中必须明确记录命令、错误和环境假设。

## 实现边界

实现应尽量小而集中。需要修改 `SceneDelegate.swift`、`Info.plist` 和必要的 project 配置以移除业务 storyboard 入口并纳入 Core Data 模型文件。新增 Swift 文件放在 `Trily/` 下按模块分组。保留 `LaunchScreen.storyboard` 作为系统启动页，不在其中写业务 UI。

不要提交 `xcuserdata/`、`*.xcuserstate` 或 DerivedData。不要修改 bundle identifier、签名设置、deployment target 或支持设备范围。
