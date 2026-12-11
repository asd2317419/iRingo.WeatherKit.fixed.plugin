# Loon 天气插件 · iRingo WeatherKit 自托管版

上游来源：[gist / guoziqiang233-byte / 76ca26e5](https://gist.github.com/guoziqiang233-byte/76ca26e563dfcfc821e48b61f952ca0f)

本仓库是上述 gist 的自托管镜像，主要用于 **Loon**（同时兼容 Surge / Stash / Shadowrocket 的脚本机制）。
差别只有一处：插件内的 `script-path` 已全部改指向本仓库的 raw 地址，不再依赖原 gist。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `iRingo.WeatherKit.fixed.plugin` | Loon 插件主体：Argument 配置项、Rule（屏蔽天气统计上报）、Script 脚本绑定 |
| `request.fixed.bundle.js` | 请求阶段脚本（约 535 KB）：注入 / 改写 WeatherKit 请求参数 |
| `response.fixed.bundle.js` | 响应阶段脚本（约 766 KB）：改写天气 / 空气质量 / 预警响应数据 |

## 安装方式

### 方式 A：直接订阅插件（推荐）

Loon → 配置 → 插件 → 添加，填入：

```
https://raw.githubusercontent.com/asd2317419/iRingo.WeatherKit.fixed.plugin/main/iRingo.WeatherKit.fixed.plugin
```

### 方式 B：手动装脚本

把两个 `*.bundle.js` 放进 Loon 的脚本目录，然后照 `.plugin` 里的 `[Script]` 段自行添加。

## 启用前必须做的两件事

1. **开启 HTTPS 解密（MITM）**，并确认 `weatherkit.apple.com` 已加入 MITM 主机名。
   插件本身不带 `[MITM]` 段，主机名需要你在 Loon 全局配置里加：
   ```
   hostname = %APPEND% weatherkit.apple.com
   ```
2. **填 Key**：默认数据源是彩云天气，需在插件参数 `API.ColorfulClouds.Token` 填彩云令牌；
   切到和风则填 `API.QWeather.Token`（可选配 `API.QWeather.Host`）。

## 参数要点

- `Weather.Provider`：`ColorfulClouds` / `WeatherKit` / `QWeather`，默认彩云。
- `DataSets`：默认开启 `airQuality,currentWeather,forecastDaily,forecastHourly,forecastNextHour,weatherAlerts`。
- `Storage` 默认 `Argument`——**插件参数优先于 BoxJs**，避免旧配置覆盖默认项。想用 BoxJs 管理就改成 `PersistentStore`。
- `LogLevel` 默认 `DEBUG`，验证完成后建议改 `WARN` 减少日志噪音。

## 维护流程

脚本使用的是 `?rev=...` 版本戳，而 **Loon 会缓存 raw 文件**。因此每次改动 JS 都要同时刷新两处 `rev`：

```bash
./bump-rev.sh          # 自动把全部 script-path 的 rev 改成当前时间戳
git add -A && git commit -m "chore: bump rev" && git push
```

另外 gist 是单个文件更新的，而 git 仓库 `main` 分支的 raw 有 CDN 缓存（通常几分钟）。刚推完就测试的话，可在 raw 地址后加 `?t=$(date +%s)` 绕过。

### 从上游同步更新

```bash
./sync-upstream.sh     # 拉取 gist 最新版，重新指向本仓库，保留本地 commit
```

脚本会在替换后提示你 review `git diff`，确认没被上游的路径改动搞乱再提交。

## 免责声明

本项目仅做文件镜像与路径重定向，脚本逻辑版权归原 gist 作者所有（见插件 `#!author` 字段）。
仅供个人学习研究使用。
