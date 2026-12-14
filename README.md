# dotnet-aspnet-cjk

ASP.NET Core 10 运行时 + 中文字体（Noto Sans CJK）的基础镜像，供 OpenFindBearings / BearingBang 的 Api 服务渲染中文分享海报使用（SkiaSharp + fontconfig + freetype）。

许可：MIT（见 [LICENSE](./LICENSE)）。

## 为什么单独做镜像

Api 容器需要 CJK 字体与 fontconfig / freetype 才能让 SkiaSharp 正常加载 native 库并输出中文海报。这套系统依赖与业务代码无关、几乎不变，但直接写在业务 Dockerfile 的最终镜像里时，`apt-get update` 会让这些层每次构建都产生新的 digest —— 结果就是**每次发版都要重新下载上百 MB**（跨境链路一抖就卡几十分钟）。

抽成独立基础镜像后，字体层固定在基础镜像里，业务镜像每次只构建、拉取业务层。

## 镜像

```
ghcr.io/openfindbearings/dotnet-aspnet-cjk:10.0-r1
```

tag 规则：

- `10.0-rN`：对应 .NET 10 运行时，`rN` 为基础镜像的修订号
- **不要覆盖已发布的 tag**。节点 `imagePullPolicy=IfNotPresent` 不会重新拉取同名 tag，覆盖了也不生效
- 升级 .NET 大版本或更换字体时，构建新 tag（如 `11.0-r1`），再改业务仓 Dockerfile 里的 `FROM`

## 构建

仓库内 Actions 页面手动触发 `build-base-image`，输入新 tag 即可；构建完成后需确认该 package 可见性为 public（首次推送默认 private）。

## 使用方式

业务仓的 Dockerfile：

```dockerfile
FROM ghcr.io/openfindbearings/dotnet-aspnet-cjk:10.0-r1 AS base
WORKDIR /app
EXPOSE 8080
USER $APP_UID
```

业务镜像不再需要安装 `fonts-noto-cjk` 等系统包，也不要再执行 `apt-get update`。

## 内容

- 基础：`mcr.microsoft.com/dotnet/aspnet:10.0`（Ubuntu 24.04）
- 系统包：`fonts-noto-cjk`、`fontconfig`、`libfontconfig1`、`libfreetype6`、`libgssapi-krb5-2`
- 已执行 `fc-cache -f` 预生成字体缓存
