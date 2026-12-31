# 粤遗（YueYi）

广东非遗 HarmonyOS 比赛版 App。

## 当前版本

- 包名：`com.yueyi.heritage`
- API：26
- 技术栈：ArkTS / ArkUI / Stage 模型 / RDB
- 已构建 HAP：`entry/build/default/outputs/default/entry-default-unsigned.hap`

## 四个主功能

1. **首页**：轮播、非遗学习区、15 个学习视频（3×3 + 横向 2×3）、更多入口。
2. **地图**：自绘高德风地图、红色荧光点、四宫格、地址参数定位、1:2000 标识、打卡照片点位。
3. **消息**：自建组 / 景区群聊、聊天室、3 秒 3 条冷却 5 秒规则。
4. **我的**：头像昵称、语言选择、设置、退出登录；设置包含字体大小、预览、夜间模式、AI 开关、语音播报。未登录显示访客头像，退出登录入口始终可见。

## 全局能力

- 中央拍照打卡按钮；
- 全局搜索（我的、拍照页隐藏搜索框）；
- 登录 / 注册 / 新建用户；
- 首次登录后的字体、预览、夜间模式引导；
- 非遗详情：视频、材料包条件显示、简介 / 故事 / 评论区；
- 搜索结果 / 暂无结果 / 工坊提交 / 七天内审核提示；
- 普通话 TTS（Core Speech Kit）；
- 小粤受限助手：只能操作本 App，敏感操作需确认，不碰支付、验证码、微信。

## 安装与测试

```powershell
$env:HDC_SERVER_PORT=''
hdc list targets
hdc install -r YueYi\entry\build\default\outputs\default\entry-default-unsigned.hap
hdc shell aa start -a EntryAbility -b com.yueyi.heritage
```

测试账号：

```text
手机号：13800138000
验证码：123456
```

未注册手机号会进入新建用户流程。

## 已知限制

- HAP 未签名，模拟器可安装，真机需要 DevEco 自动签名或 AGC 调试证书；
- 地图为主页内 WebView 加载高德 JS API（需联网拿瓦片），离线时退化为空白底图；
- 相机在模拟器回退为演示照片；
- 小粤语音输入依赖本地 sherpa-onnx 服务（8010 端口），未启动时输入框仍可打字；
- 后端为 SQLite 演示实例，正式环境请用 docker-compose 的 PostgreSQL。

## 2026-12-13 重构记录

| 类别 | 内容 |
|---|---|
| 设计系统 | `common/Theme.ets` 新增 `Space` / `Metrics` / `Type`，全站页边距统一 20vp（28 文件 127 处） |
| 界面重排 | 首页分段胶囊 + 短视频入口、地图四宫格、消息三层结构、我的页行样式、详情页主图统一 220vp |
| 缺陷修复 | 首页 `Scroll.overlay()` 吞掉全部触摸（内容区点不动、滑不动）；系统返回键未接管（浮层内按返回会直接退出应用） |
| 功能补齐 | 登录态 Preferences 持久化、门票接后端 `/tickets`、工坊上报审核回流 |
| 代码清理 | 移除 `chatsearch_old` 死路由、`markerLayer`/`glowDot` 失效自绘点位 |

## 文档

- [技术文档](../docs/粤遗-技术文档.md)
- [问题与待办](../docs/粤遗-问题与待办.md)
- [测试记录](../docs/粤遗-测试记录.md)
