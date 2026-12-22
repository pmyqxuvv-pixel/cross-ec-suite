# 山西铎迦科技后台管理系统

山西铎迦科技的公开官网和管理后台。后端使用 Spring Boot 和 Maven，前端使用 Vue 2 和 Vue CLI。后台包含官网内容维护、组织架构、用户、角色、菜单及系统监控。

## 本地环境

准备 JDK 17、Maven、Node.js、MySQL 8 和 Redis。本机默认使用 MySQL `localhost:3306` 的 `cross-ec-suite` 库和 Redis `localhost:6379`。数据库连接配置在 [`application-druid.yml`](duojia-admin/src/main/resources/application-druid.yml)，Redis 和后端端口配置在 [`application.yml`](duojia-admin/src/main/resources/application.yml)。上传目录可用环境变量 `DUOJIA_UPLOAD_PATH` 指定。

### 数据库

新环境先创建 `cross-ec-suite` 库，再从项目根目录登录 MySQL，选中该库后执行以下命令。

```sql
CREATE DATABASE IF NOT EXISTS `cross-ec-suite` CHARACTER SET utf8mb4;
USE `cross-ec-suite`;
SOURCE sql/duojia_20260417.sql;
SOURCE sql/quartz.sql;
SOURCE sql/website.sql;
```

仍使用上游演示数据的库先备份，选中目标库后执行 [`sql/migrate_duojia.sql`](sql/migrate_duojia.sql)。该脚本更新管理员和公司根部门，清理能识别的官方演示记录，保留管理员的密码哈希和权限。管理员登录名为 `huyulong`。升级后请重新登录。

已运行的铎迦后台只需在现有库执行 [`sql/website.sql`](sql/website.sql) 来安装官网模块。重复执行会保留现有草稿、已发布内容和菜单设置。

### 后端

在项目根目录执行以下命令，默认监听 `8080`。

```powershell
mvn clean package
.\bin\run.bat
```

在 IntelliJ IDEA 中重新加载根目录的 Maven 工程后，也可运行 `com.duojia.DuojiaApplication`。其他平台可执行 `java -jar duojia-admin/target/duojia-admin.jar`。

### 前端

在另一个终端执行以下命令。

```powershell
cd duojia-ui
npm ci
npm run dev
```

如果终端仍停在更名前的 `ruoyi-ui`，请先执行 `Set-Location 'D:\idea\git\cross-ec-suite\duojia-ui'`，再启动前端。

浏览器打开 `http://localhost`，或使用终端显示的地址。前端开发代理默认指向 `http://localhost:8080`。如需同时运行两个后端，可给 `run.bat` 传入 `--server.port=8081`，并在启动前端前设置 `$env:DEV_PROXY_TARGET = 'http://localhost:8081'`。

如端口 `80` 被占用，可执行 `npm run dev -- --port 5173`，然后打开 `http://localhost:5173`。发布前端需在 `duojia-ui` 中执行 `npm run build:prod`。

## 官网维护

访客打开 `/` 查看首页，`/portal/more` 查看业务详情。员工从 `/login` 登录后进入 `/index` 管理后台。

1. 登录后台并打开 **官网管理 → 内容管理**。可以维护公司标志、首页轮播、公司简介、业务、常见问题、联系方式和搜索结果标题与描述。
2. 修改后先点击 **保存草稿**。如需更换图片，可以上传，也可以使用有效的图片地址。
3. 点击 **发布到官网**，访客才会看到草稿中的内容。页面上的 **查看线上官网** 始终打开当前已发布的版本。

官网与后台使用同一个前端应用，部署时需保留 Vue history 路由回退，并将 `/prod-api/` 转发到 Spring Boot。公开接口只读取已发布版本。后台读取、编辑和发布分别对应 `website:content:query`、`website:content:edit` 和 `website:content:publish`，可以按角色分别授权。发布和保存包含版本检查，以免覆盖另一位编辑的修改。

初始文案和图片用于网站上线前的内容校对。公司对外电话、邮箱、地址、微信和二维码可在后台填写并发布。

官网示例照片存于 `duojia-ui/public/website-media`，来自 Unsplash。货轮航拍由 [Venti Views](https://unsplash.com/photos/FPKnAO-CF6M) 拍摄，已调整构图和色调。其余照片为 [Homa Appliances 的分拣线](https://unsplash.com/photos/3iZ5u1rEEr8)、[Timelab 的港口](https://unsplash.com/photos/yx20mpDyr2I) 和 [Rocker Sta 的机场](https://unsplash.com/photos/RSYBi_1fhfM)。
