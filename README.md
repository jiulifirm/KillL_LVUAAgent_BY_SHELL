# Kill LVUAAgent by Shell

通过 Shell 脚本终止并卸载 LVUAAgent / DLP 相关进程及安装目录。

## 背景

该脚本用于清理安装在 `/opt/LVUAAgentInstBaseRoot/` 下的 LVUAAgent 相关进程与文件。

相关进程包括：

- `dvc-daemon-exe`
- `dvc-core-exe`
- `dvc-filemonitorcontroller-exe`
- `dlpservice`
- `dlpcheck`
- `dlpocr`
- 以及可能存在的 `LVS` 相关进程

## 文件说明

- `uninstall_lvua_agent.sh`：主脚本，执行进程终止与目录删除。

## 使用方法

```bash
# 赋予执行权限
chmod +x uninstall_lvua_agent.sh

# 以 root 权限运行
sudo ./uninstall_lvua_agent.sh
```

## 脚本功能

1. 终止相关进程（使用 `pkill` 与补充的 `ps + kill` 方式）
2. 在 macOS 上自动移除目录的不可变标志（`chflags -R noschg`）
3. 删除 `/opt/LVUAAgentInstBaseRoot/` 目录
4. 输出执行进度与后续检查建议

## 注意事项

- 需要 root 权限运行
- 操作不可逆，请在执行前确认
- `chflags` 为 macOS 专用命令；在 Linux 上会自动跳过该步骤
- 建议执行后手动检查：
  - `ps aux | grep -E 'dvc-|dlp|LVS|LVUA'`
  - `ls -la /opt/ | grep LVUA`
- 如需彻底清理，还可检查系统服务（LaunchDaemons / systemd）

## 参考

删除步骤参考了公开 Gist：https://gist.github.com/sunsheng/12cab399b4bae604428eb94b356e73f7

## 免责声明

本脚本仅供学习与研究使用。使用前请确保符合相关法律法规及公司政策。作者不对因使用本脚本造成的任何损失承担责任。
