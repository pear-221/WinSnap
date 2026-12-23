# WinSnap

给 Windows 拍一张系统快照：一条命令导出 sysinfo.csv 和 report.html，普通用户权限就行。

```
powershell -ExecutionPolicy Bypass -File .\collect.ps1 -OutDir .\report
```

跑完打开 report.html，系统版本、CPU、逻辑磁盘、内存 Top 10 进程、运行中服务数和 HKCU Run 自启动项都在里面。sysinfo.csv 是同一份数据的单行汇总，方便丢进 Excel 做前后对比。不传 -OutDir 时默认写到当前目录的 report 文件夹。

![report.html 示例](sample.png)

## 两个坑

- PowerShell 5.1 的 `Export-Csv` / `Out-File` 要显式 `-Encoding UTF8`，`ConvertTo-Html` 出来的页面还得在 `<head>` 后补 `<meta charset="utf-8">`，不然中文系统名在浏览器里是乱码。
- HKCU 的 Run 键在干净用户下可能不存在，脚本里用 try/catch 兜成 `(none)`，否则 `$ErrorActionPreference = "Stop"` 会把整个脚本直接停掉。

