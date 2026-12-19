# 江西山姆精选购

独立商城项目，当前测试部署使用 Cloudflare Pages（前端）+ Cloudflare Worker（API）+ D1（数据库）。后续迁移到中国大陆云服务器时，保留前端页面、业务 API 与 SQL 数据模型，迁移数据库数据和图片存储即可。

## 当前部署信息
- D1 数据库：`jiangxi-sams-shop-db`
- D1 database_id：`bbf7e134-67d6-4652-8575-c873f02af1dc`
- 生产分支：`main`
- 前端目录：`public`
- API Worker 入口：`src/worker.js`
- Worker：`jiangxi-sams-shop-api`
- Worker API：`https://jiangxi-sams-shop-api.s7886524.workers.dev/api`

## 当前线上入口
- 商城：`https://jiangxi-sams-shop.pages.dev`
- 固定版本预览：`https://b2d621f4.jiangxi-sams-shop.pages.dev`
- 管理后台：`https://jiangxi-sams-shop.pages.dev/admin.html`
- 店主首次初始化：`https://jiangxi-sams-shop.pages.dev/setup.html`
- 订单查询：`https://jiangxi-sams-shop.pages.dev/lookup.html`
- API 健康检查：`https://jiangxi-sams-shop-api.s7886524.workers.dev/api/health`

## 功能
公开商品目录、购物袋、收货信息、订单提交、服务端价格核算、库存预留、超时释放、订单查询；管理员登录、商品与库存管理、订单状态与物流管理、多管理员账号、商城付款/配送说明、发货 CSV、采购汇总 CSV。当前没有接入微信/支付宝等在线支付网关，顾客按店铺公布的付款说明自行付款，管理员核验后更新订单状态。

## 首次店主账号初始化
1. 在 Cloudflare Dashboard → Workers & Pages → `jiangxi-sams-shop-api` → Settings → Variables and Secrets 添加 Secret：`ADMIN_BOOTSTRAP_KEY`。请使用密码管理器生成至少 32 个随机字符。
2. 打开 `/setup.html`，输入同一个临时密钥，创建店主账号。用户名 4–24 位，密码至少 12 位。
3. 创建成功后，立即回到 Worker 设置中删除 `ADMIN_BOOTSTRAP_KEY`。
4. 以后新增管理员在后台「管理员」页面完成。

## 安全与密钥
- `DATA_ENCRYPTION_KEY` 已配置。它用于 AES-GCM 加密顾客姓名、电话、详细地址和备注。**绝对不要删除或更换**，否则历史订单隐私字段将无法解密。
- `ADMIN_BOOTSTRAP_KEY` 仅在第一次创建店主账号前临时配置，创建成功后必须删除。
- 不要将任何密钥、管理员密码或 API Token 提交到 GitHub，也不要发到聊天中。
- 管理员密码使用 PBKDF2-SHA256 哈希；后台会话 Token 只以 SHA-256 哈希存储。

## 自动部署
GitHub Actions 已配置 Worker 和 Pages 自动部署。请在 GitHub 仓库 Settings → Secrets and variables → Actions 添加仓库 Secret：
- Name：`CLOUDFLARE_API_TOKEN`
- Value：你在 Cloudflare 创建的 API Token（不要发给任何人）

Token 需要 Account 范围的 Workers Scripts:Edit、Cloudflare Pages:Edit、D1:Edit 权限。账号 ID 已写入工作流，不需要另建 `CLOUDFLARE_ACCOUNT_ID` Secret。Worker 工作流会先执行远程 D1 migrations，再部署 Worker。

## 数据库
迁移文件位于 `migrations/`。`0001_initial.sql` 建立基础表，`0002_prevent_duplicate_fulfillment.sql` 为发货扣库存增加防重复索引。当前线上 D1 已初始化 8 张业务表并已应用发货防重索引。后续新增数据库字段或表时，必须新增递增编号的 migration 文件，不要直接修改已应用的旧 migration。

## 本地部署参考
项目使用 Wrangler。先执行：
```sh
npx wrangler d1 migrations apply jiangxi-sams-shop-db --remote
npx wrangler deploy
npx wrangler pages deploy public --project-name=jiangxi-sams-shop --branch=main
```

## 迁移到中国大陆服务器
后续迁移时：
1. 导出 D1 数据并导入国内 MySQL/PostgreSQL/SQLite 兼容数据库（按最终服务器架构确定）。
2. 将 Worker API 改为国内服务器 API，保持接口路径与 JSON 字段兼容，前端只需切换 API_BASE。
3. 商品图片迁移到国内对象存储/CDN。
4. 购买并备案域名，切换 DNS，完成 HTTPS 与接口联调。
5. 全量测试下单、并发库存、订单查询、取消/过期释放、后台权限、发货清单后再正式切换。
