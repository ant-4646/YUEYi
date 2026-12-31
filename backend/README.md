# 粤遗 FastAPI + PostgreSQL 后端

这是一个**可运行的骨架**，不是已经上线的服务。当前客户端仍未切换到这些接口。

## 数据导入

本地 App 的种子数据已导出到：

```text
backend/app/data/seed_content.json
```

后端启动时自动导入：

```text
非遗 20、活动 8、工坊 8、地图点 14、
课程 5、课程小节 20、评论 5、打卡 2、
群聊 3、群消息 6、商品 6
```

## 管理后台

启动后访问：

```text
http://localhost:8000/admin/
```

管理员账号：

```text
手机号：13900000000
密码：启动前通过 ADMIN_PASSWORD 设置（至少 12 个字符）
```

升级后需重新登录后台。旧版内置的演示管理员密码会停用。设置 `ADMIN_PASSWORD` 后启动服务可更新管理员密码。请配置固定的随机 `SECRET_KEY`，否则服务每次启动会生成新密钥，已有会话随之失效。

工坊审核通过时需要输入纬度和经度，客户端进入地图时会拉取新点位。旧版已经审核通过的工坊缺少坐标，需要另行补录点位。

升级旧数据库前请备份。若已有相同用户和活动的重复票据，需先核对并处理重复记录，数据库才能建立预约唯一索引。

后台包含：

- 数据概览：非遗、活动、商品、用户、门票、创作者审核数；
- 创作者审核：查看申请方向，通过 / 驳回；
- 内容与商品：非遗、活动、商品、门票列表；
- 用户与门票：用户列表。

后台接口需要：

```text
Authorization: Bearer <管理员 Token>
```

> 已用 SQLite 实际启动验证：管理员登录、普通用户 403、创作者申请、后台通过、客户端状态查询全部跑通。
> 客户端创作者中心已接 `/creator/status`、`/creator/apply`，审核仍由后台执行。
> 客户端默认请求 `http://10.0.2.2:8000/api/v1`（模拟器访问主机）；真机需改 LAN IP。
>
> 本机未安装 PostgreSQL，因此当前验证实例是 SQLite；正式环境请用下方 Docker Compose 启动 PostgreSQL。

## 已实现

```text
GET  /api/v1/health
POST /api/v1/auth/code          演示验证码
POST /api/v1/auth/login         手机号 + 123456，返回 token
GET  /api/v1/heritage           非遗列表 / ?q=搜索
GET  /api/v1/heritage/{id}
GET  /api/v1/events
GET  /api/v1/tickets            需要 Bearer token
POST /api/v1/tickets
GET  /api/v1/products           支持 ?category=成品|半成品|工具共享|材料
GET  /api/v1/cart
POST /api/v1/cart
DELETE /api/v1/cart/{id}
POST /api/v1/agent/chat         本地规则助手
POST /api/v1/agent/ask          DeepSeek 非遗问答，需要粤遗登录
POST /api/v1/asr/transcribe     需要配置云端 ASR
```

## 小粤云端问答

在后端目录复制 `.env.example` 为 `.env`，将自己的 DeepSeek API Key 填入
`DEEPSEEK_API_KEY`，然后重启后端。默认模型为 `deepseek-flash`，可通过
`DEEPSEEK_MODEL` 调整。Docker Compose 同样从 `.env` 读取这两项。

客户端登录后可以向小粤提问。应用导航仍由本地规则处理，文字问题会经过粤遗后端发送到 DeepSeek。
演示登录使用固定验证码，使用付费密钥的后端应在受控的测试环境中运行。

## 启动

### Docker Compose（推荐）

```bash
cd backend
copy .env.example .env
# 在 .env 设置 ADMIN_PASSWORD 和至少 32 个字符的随机 SECRET_KEY
docker compose up --build
```

- API: `http://localhost:8000`
- Swagger: `http://localhost:8000/docs`
- PostgreSQL: `localhost:5432`，库/用户/密码均为 `yueyi`

### 本机运行

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload --port 8000
```

## 演示登录

```text
手机号：任意 11 位
验证码：123456
```

这是演示逻辑，没有接真实短信服务。

## ASR

`/api/v1/asr/transcribe` 在未配置时返回 `503`，不会伪造识别结果。配置：

```env
ASR_PROVIDER=openai
ASR_API_KEY=...
ASR_BASE_URL=https://api.openai.com/v1/audio/transcriptions
```

其他服务商需要在 `app/api.py` 中增加对应适配。

## 还没做

- App 端 HTTP 对接；
- 真实短信；
- 真实支付；
- 云端 ASR Key；
- 部署、HTTPS、限流、风控；
- 管理后台。

## 客户端联调顺序

1. 启动后端；
2. 用 `/auth/login` 拿 token；
3. 把客户端 `AppDatabase` 的只读数据换成 `/heritage`、`/events`、`/products`；
4. 购物车、门票改为服务端接口；
5. 最后再接 `/agent/chat` 和 `/asr/transcribe`。
