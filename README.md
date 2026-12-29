# MOQ Roblox Studio Project

这是 MOQ 项目的 Roblox Studio 安全基础版，面向你自己创建或获准编辑的 Roblox 体验。

## 当前包含
- 手机触控与电脑键盘均可使用的 MOQ 控制面板
- 可调整的项目配置模块
- 后续功能开发路线图

## 安装
1. 在 Roblox Studio 打开你自己的体验。
2. 在 Explorer 中找到 ReplicatedStorage，创建 ModuleScript，命名为 `MOQConfig`。
3. 将 `src/ReplicatedStorage/MOQConfig.lua` 的内容复制进去。
4. 在 StarterPlayer > StarterPlayerScripts 中创建 LocalScript，命名为 `MOQClient`。
5. 将 `src/StarterPlayerScripts/MOQClient.client.lua` 的内容复制进去。
6. 点击 Play 测试。电脑可按 RightShift 显示/隐藏面板；手机可点屏幕上的 MOQ 按钮。

## 安全范围
本仓库只用于 Roblox Studio 中自己拥有或获准编辑的体验。不会提供 Delta 注入器加载器、绕过游戏安全机制、操纵他人体验或针对其他玩家的作弊功能。
