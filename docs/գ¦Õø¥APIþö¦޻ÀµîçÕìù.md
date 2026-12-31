# 粤遗 · 地图 API 申请与接入指南

> 当前工程状态：无 AGC 团队、无签名配置、无 Map Kit 配置文件。  
> 当前已接入：WebView + Leaflet 演示底图，用于无 Key 展示真实道路和标记。  
> 正式版建议：切换为华为 Map Kit 原生地图。

---

## 1. 当前检查结果

```text
华为账号：hid834****
AGC 团队：No teams found
签名配置：signingConfigs: []
Map Kit 配置：无 agconnect-services.json
```

因此目前无法直接创建 Map Kit 应用和获取 client_id。

---

## 2. 方案 A：华为 Map Kit（推荐）

### 2.1 创建或加入开发者团队

1. 打开 <https://developer.huawei.com/consumer/cn/>
2. 登录后进入“控制台”
3. 进入“我的团队”
4. 创建团队或加入已有团队
5. 完成实名认证

### 2.2 创建 AGC 应用

在 AppGallery Connect 中：

```text
应用名称：粤遗
包名：com.yueyi.heritage
平台：HarmonyOS
设备类型：手机
分类：应用
```

### 2.3 配置签名

1. DevEco Studio → File → Project Structure → Signing Configs
2. 登录华为账号并自动生成调试签名
3. 记录证书 SHA256 指纹

### 2.4 开通 Map Kit

在 AGC 应用下：

```text
增长 → Map Kit → 开通
```

绑定签名证书 SHA256。

### 2.5 下载配置文件

在 AGC 应用设置中下载：

```text
agconnect-services.json
```

放到：

```text
YueYi/entry/agconnect-services.json
```

### 2.6 需要提供给开发的内容

任选其一：

- `agconnect-services.json`
- 或 AGC 应用中的 `client_id`
- 或 AGC 应用页面截图（含包名和应用 ID）

拿到后开发侧负责：

- 接入 `MapComponent`
- 替换当前自绘地图
- 保留“真实地图”降级
- 标记工坊、活动、打卡点
- 接入定位、地址搜索
- 真机验证

---

## 3. 方案 B：高德 Web API（较快）

适合时间紧、先做 H5 地图演示。

### 3.1 申请

1. 打开 <https://lbs.amap.com/>
2. 注册并完成实名认证
3. 创建应用
4. 添加 Key，服务平台选择“Web 端（JS API）”
5. 配置域名白名单

### 3.2 需要提供

```text
高德 Web JS API Key
安全密钥（如果开启）
```

开发侧会：

- 用 WebView 加载高德 H5 地图
- 标记工坊/活动
- 点击标记回传原生详情卡
- 保留自定义地图降级

注意：WebView 体验不如 Map Kit，且依赖网络。

---

## 4. 当前演示底图说明

当前版本在“地图 → 真实地图”中接入了 Leaflet 演示底图：

- 显示真实道路、城市名
- 显示红点标记
- 可缩放、拖动
- 不需要 Key

限制：

- 底图仅用于演示，正式发布前应替换为有授权的 Map Kit 或高德 Key。
- 当前模拟器网络不稳定，正式演示建议提前缓存或使用真机。
- 坐标目前使用 WGS-84 示例数据，接高德底图时需要做 GCJ-02 偏移校正。

---

## 5. 建议顺序

```text
1. 先创建/加入华为开发者团队
2. 创建 AGC 应用并配置调试签名
3. 开通 Map Kit
4. 下载 agconnect-services.json
5. 把文件交给开发
6. 开发替换真实地图并真机验证
```

如果短期内团队审核下不来，先用当前 Leaflet 演示版答辩，正式包再切 Map Kit。
