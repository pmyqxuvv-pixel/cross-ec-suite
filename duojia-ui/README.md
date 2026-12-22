# 山西铎迦科技后台前端

在项目根目录打开 PowerShell，安装锁定版本的依赖并启动开发服务。

```powershell
cd duojia-ui
npm ci
npm run dev
```

前端默认地址为 http://localhost:80，开发接口默认转发到 http://localhost:8080。后端使用其他端口时，在同一 PowerShell 窗口设定环境变量后启动。

```powershell
$env:DEV_PROXY_TARGET = 'http://localhost:8081'
npm run dev
```

npm 下载中断时，可以使用镜像重试。

```powershell
npm ci --registry=https://registry.npmmirror.com
```

## 构建

```powershell
npm run build:stage
npm run build:prod
```
