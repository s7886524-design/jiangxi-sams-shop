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

## 当前部署地址
- 商城：`https://jiangxi-sams-shop.pages.dev`
- 商城版本部署地址：`https://b2d621f4.jiangxi-sams-shop.pages.dev`
- API：`https://jiangxi-sams-shop-api.s7886524.workers.dev`

## 自动部署
仓库已加入 GitHub Actions 工作流。由于 Cloudflare 的 GitHub Pages 集成当前返回安装异常，首版已通过 Cloudflare Direct Upload 部署；后续自动部署使用 Wrangler。请在 GitHub 仓库 Settings → Secrets and variables → Actions 中添加 `CLOUDFLARE_API_TOKEN`。该 Token 需有 Account 范围的 Workers Scripts:Edit、Cloudflare Pages:Edit、D1:Edit 权限。不要把 Token 发到聊天或提交进代码。

## 首次店主账号初始化
在 Cloudflare Dashboard → Workers & Pages → `jiangxi-sams-shop-api` → Settings → Variables and Secrets 添加 `ADMIN_BOOTSTRAP_KEY`（自选强随机值，临时使用）。然后访问 `/setup.html` 创建店主账号。成功后立即删除该 secret。`DATA_ENCRYPTION_KEY` 已配置，请勿更换，否则旧订单的收货信息将无法解密。

## 安全配置
必须配置 Worker secrets：`ADMIN_BOOTSTRAP_KEY`、`DATA_ENCRYPTION_KEY`、`SESSION_SECRET`。不要将密钥写入仓库。首次初始化管理员时使用一次性 bootstrap key；初始化后立即撤销该 key。客户姓名、电话、详细地址、备注使用 AES-GCM 加密后存储。

## 本地/部署
本项目使用 Wrangler。先执行 `wrangler d1 migrations apply jiangxi-sams-shop-db --remote`，再部署 Worker。Pages 连接此 GitHub 仓库，构建命令留空，输出目录设为 `public`。Pages Functions 暂不使用，API 由独立 Worker 提供。

请先在 Cloudflare Worker 设置 D1 binding：变量名 `DB`，选择上述数据库；再添加三个 secrets。Worker 名称 `jiangxi-sams-shop-api`。
