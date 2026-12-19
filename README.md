# 江西山姆精选购

独立商城项目：Cloudflare Pages（前端）+ Cloudflare Worker（API）+ D1（数据库）。

## 当前部署信息
- D1 数据库：`jiangxi-sams-shop-db`
- D1 database_id：`bbf7e134-67d6-4652-8575-c873f02af1dc`
- 生产分支：`main`
- 前端目录：`public`
- API Worker 入口：`src/worker.js`

## 功能范围
公开商品目录、购物车、收货信息、下单、订单查询；管理员登录、商品与库存管理、订单管理、管理员账号、CSV 导出。下单由服务端按数据库价格核算，并预留库存。未接入任何支付网关，付款由商家核验。

## 安全配置
必须配置 Worker secrets：`ADMIN_BOOTSTRAP_KEY`、`DATA_ENCRYPTION_KEY`、`SESSION_SECRET`。不要将密钥写入仓库。首次初始化管理员时使用一次性 bootstrap key；初始化后立即撤销该 key。客户姓名、电话、详细地址、备注使用 AES-GCM 加密后存储。

## 本地/部署
本项目使用 Wrangler。先执行 `wrangler d1 migrations apply jiangxi-sams-shop-db --remote`，再部署 Worker。Pages 连接此 GitHub 仓库，构建命令留空，输出目录设为 `public`。Pages Functions 暂不使用，API 由独立 Worker 提供。

请先在 Cloudflare Worker 设置 D1 binding：变量名 `DB`，选择上述数据库；再添加三个 secrets。Worker 名称 `jiangxi-sams-shop-api`。
