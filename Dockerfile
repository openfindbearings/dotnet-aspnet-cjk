# 中文海报字体基础镜像（2026-12-14）
#
# 用途：OpenFindBearings / BearingBang 的 Api 容器用 SkiaSharp 渲染中文分享海报，
#   需要 CJK 字体以及 fontconfig / freetype 等系统库。这些依赖与 .NET 运行时无关、
#   极少变动，但安装在最终镜像里时每次构建都会因 apt 索引变化产生新的层 digest，
#   导致每次发版都要重新下载上百 MB。抽成独立基础镜像后，业务镜像只构建/拉取业务层。
#
# 升级方式：.NET 大版本或字体变更时构建新 tag（如 10.0-r2），不要原地覆盖同名 tag——
#   节点 imagePullPolicy=IfNotPresent 不会重拉，覆盖了也不会生效。

FROM mcr.microsoft.com/dotnet/aspnet:10.0

# Ubuntu 24.04 的 aspnet 基础镜像不再自带 fontconfig；缺 libfontconfig1 / libfreetype6 时
# SkiaSharp 的 native 库加载会直接 SIGSEGV（容器启动即崩溃，非托管异常）。
# libgssapi-krb5-2 供 Npgsql 探测 Kerberos。
# fontconfig 提供 fc-cache（仅 libfontconfig1 没有可执行文件）。
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       fonts-noto-cjk fontconfig libfontconfig1 libfreetype6 libgssapi-krb5-2 \
    && rm -rf /var/lib/apt/lists/*

# 预生成字体缓存：避免容器首次渲染海报时扫描整个字体目录
RUN fc-cache -f

LABEL org.opencontainers.image.title="dotnet-aspnet-cjk" \
      org.opencontainers.image.description="ASP.NET Core 10 runtime with CJK fonts for SkiaSharp poster rendering" \
      org.opencontainers.image.source="https://github.com/openfindbearings/dotnet-aspnet-cjk"
