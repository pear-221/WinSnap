# win-inspect

Windows 单机巡检脚本，输出 sysinfo.csv 和 report.html。普通用户权限就能跑，不需要管理员。

## 跑一下

```
powershell -ExecutionPolicy Bypass -File .\collect.ps1 -OutDir .\report
```

不传 -OutDir 时默认写到当前目录的 report 文件夹。

## 采集什么

- 系统版本、架构、CPU 型号和逻辑核数
- 逻辑磁盘容量和剩余空间
- 内存占用前 10 的进程
- 进程总数、运行中的服务数
- HKCU Run 自启动项

sysinfo.csv 是一行汇总，report.html 多带两张表（Top 10 进程、磁盘），浏览器直接打开。

## 写的时候踩的两个坑

- PowerShell 5.1 的 `Export-Csv` / `Out-File` 要显式 `-Encoding UTF8`，`ConvertTo-Html` 出来的页面还得在 `<head>` 后补 `<meta charset="utf-8">`，不然中文系统名在浏览器里是乱码。
- HKCU 的 Run 键在干净用户下可能不存在，脚本里用 try/catch 兜成 `(none)`，否则 `$ErrorActionPreference = "Stop"` 会把整个脚本直接停掉。
