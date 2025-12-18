# Linux 命令特工 🕵️

一个有趣的 Linux 命令学习闯关游戏！通过实战场景掌握常用的运维命令。

## 快速开始

```bash
cd linux-command-agent
./start.sh
```

或者直接运行：

```bash
./game.sh
```

## 游戏特色

- 🎮 **16个精心设计的关卡**
- 📚 **场景化学习** - 每关都有真实的运维场景
- 🏆 **成就系统** - 追踪你的学习进度
- 💾 **进度保存** - 随时继续上次的学习

## 关卡内容

| 关卡 | 名称 | 学习内容 |
|-----|------|---------|
| 1 | 文件清理大师 | xargs 批量删除 |
| 2 | 文件统计专家 | wc 统计文件数 |
| 3 | 连接监控员 | netstat/ps 查看连接 |
| 4 | 配置侦探 | grep 过滤配置 |
| 5 | 日志分析师 | journalctl 查看日志 |
| 6 | 磁盘管理员 | du 查看目录大小 |
| 7 | 打包专家 | zip 打包文件 |
| 8 | 环境配置师 | 配置 JDK 环境变量 |
| 9 | 资源监控员 | ulimit 文件描述符 |
| 10 | 进程侦探 | lsof 统计进程文件 |
| 11 | 防火墙守卫 | firewall-cmd 端口管理 |
| 12 | 传输特工 | sftp 文件传输 |
| 13 | 端口猎人 | lsof/netstat 查看端口 |
| 14 | 网络监视器 | watch 实时监控 |
| 15 | 日志追踪者 | tail -f 实时日志 |
| 16 | 终极挑战 | 综合测试 |

## 命令速查

```bash
# 批量删除文件
ls | grep xxx | xargs -n 10 rm -fr

# 统计文件数
ll | wc -l

# 查看目录大小
du -sh /path

# 查看端口占用
lsof -i :8080
netstat -an | grep 8080

# 实时查看日志
tail -100f app.log

# 防火墙开放端口
firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --reload

# 实时监控
watch -n 1 "lsof -i | grep ESTABLISHED"
```

## 项目结构

```
linux-command-agent/
├── game.sh          # 主程序
├── start.sh         # 启动脚本
├── lib/
│   └── common.sh    # 公共函数库
├── levels/
│   ├── level_1.sh   # 第1关
│   ├── level_2.sh   # 第2关
│   └── ...          # 更多关卡
└── data/            # 练习数据目录
```

## 系统要求

- Bash 4.0+
- 支持 Linux / macOS

## 学习建议

1. 按顺序完成每个关卡
2. 认真阅读每关的命令讲解
3. 动手完成练习题
4. 回顾知识点总结
5. 最后通过终极挑战检验学习成果

祝你学习愉快！ 🎉
