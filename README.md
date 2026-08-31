# ORCA Hand V1 Feetech Ubuntu PC

Ubuntu 电脑端独立运行包，适用于 **ORCA Hand V1 左手 + Feetech SCServo 17 舵机 + 摄像头**。
摄像头识别和飞特串口控制都在 Ubuntu 电脑或虚拟机中运行，**不需要树莓派**。

## 支持环境

- Ubuntu 22.04/24.04 或兼容 Debian 系统
- `x86_64` 处理器
- USB 摄像头或虚拟机可见的摄像头设备
- 直接连接电脑或直通虚拟机的 Feetech USB 串口适配器

## 一键安装

在 Ubuntu 终端执行：

```bash
curl -fsSL https://raw.githubusercontent.com/ROHI-chuangshiji/rohi_hand_pc/v1.0.0/bootstrap.sh \
  | ORCA_REPO_URL=https://github.com/ROHI-chuangshiji/rohi_hand_pc.git \
    ORCA_REF=v1.0.0 bash
```

安装器会下载本仓库到 `~/orca_hand_control/`，创建 `~/orca_hand_pc/venv/`，安装 Ubuntu
系统包和 x86_64 OpenCV/MediaPipe 依赖，并运行不会驱动舵机的完整性检查。安装器不会自动
校准、张紧或启动舵机。

也可以手动安装：

```bash
git clone --depth 1 --branch v1.0.0 \
  https://github.com/ROHI-chuangshiji/rohi_hand_pc.git ~/orca_hand_control
cd ~/orca_hand_control
./install.sh
```

## 版本规则

- 当前正式版本为 **V1.0.0**，对应 Git Tag `v1.0.0`。
- 客户安装必须使用 Release/Tag，不使用会持续变化的 `main` 分支。
- `main` 只用于后续开发；新功能完成验证后，以新的版本号和 Git Tag 发布。
- 已安装设备的现场校准文件和姿态文件应先备份，再按后续升级说明迁移。

## 摄像头与 VirtualBox 硬件连接

直接运行 Ubuntu 时，把摄像头接到电脑并确认用户有视频设备权限。使用 VirtualBox 时，
先在虚拟机设置中选择 `USB 3.0 (xHCI)`，再在虚拟机窗口菜单选择 `设备 > USB`，勾选
Feetech USB 串口适配器和摄像头。不要同时让宿主机摄像头软件占用该 USB 摄像头。

进入 Ubuntu 后检查：

```bash
ls -l /dev/video*
v4l2-ctl --list-devices
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

产品默认使用 `MJPG 320x240@30`，这是当前跟手性更好的模式。启动脚本会先实际取帧
检查摄像头；如果当前摄像头或虚拟机的 MJPG 不稳定，可在配置中切换到 YUYV。

查看摄像头支持的格式：

```bash
v4l2-ctl --list-formats-ext -d /dev/video0
```

如需调整设备或格式，编辑 `~/orca_hand_control/orca-hand.env`，例如：

```bash
ORCA_CAMERA=/dev/video0
ORCA_CAMERA_WIDTH=320
ORCA_CAMERA_HEIGHT=240
ORCA_CAMERA_FPS=30
ORCA_CAMERA_PIXEL_FORMAT=MJPG
```

### 花屏、条纹或画面卡住

如果网页出现花屏、彩色条纹、画面撕裂或长期不更新：

1. 停止跟随：`./gesture_follow.sh stop`
2. 确认摄像头只被 Ubuntu/虚拟机使用，并重新拔插摄像头。
3. VirtualBox 必须使用 `USB 3.0 (xHCI)`，重新从 `设备 > USB` 勾选摄像头。
4. 在 Ubuntu 执行以下命令，必须显示 `Camera OK`。该检查使用与正式服务相同的
   OpenCV 取帧流程：

```bash
cd ~/orca_hand_control
source ./orca_env.sh
"$ORCA_PYTHON" camera_check.py \
  --camera "$ORCA_CAMERA" \
  --width "$ORCA_CAMERA_WIDTH" \
  --height "$ORCA_CAMERA_HEIGHT" \
  --fps "$ORCA_CAMERA_FPS" \
  --pixel-format "$ORCA_CAMERA_PIXEL_FORMAT"
```

如果检查超时或无法解码，不要启动跟随服务；先更换 USB 端口/线缆或改用实体 Ubuntu
电脑测试。
如果 MJPG 出现花屏、条纹或无帧，可在 `orca-hand.env` 中改为备用模式：

```bash
ORCA_CAMERA_PIXEL_FORMAT=YUYV
```

YUYV 会降低压缩传输引起的花屏概率，但在部分 VirtualBox 环境中实际帧率可能较低。
修改后重新启动跟随服务；恢复默认 MJPG 时把该值改回 `MJPG`。

默认摄像头为 `/dev/video0`。如果设备名称不同，编辑 `~/orca_hand_control/orca-hand.env`：

```bash
ORCA_CAMERA=/dev/video2
```

如果有多个串口适配器，可以把
`orca_core/models/v1/orcahand-left/config.yaml` 中的 `port: auto` 改为实际串口，例如
`port: /dev/ttyUSB0`。

安装器首次把用户加入 `dialout` 后，需要注销重新登录或重启虚拟机：

```bash
sudo reboot
```

## 三项产品功能

### 1. 整手舵机校准

接好飞特串口，打开舵机电源，并确保灵巧手周围没有障碍物：

```bash
cd ~/orca_hand_control
./calibrate_hand.sh
```

校准会驱动 17 个舵机寻找机械限位。全程观察机构；出现卡滞、异响或方向异常时立即按
`Ctrl+C` 并切断舵机电源。

### 2. 锁定舵机并手动紧线

```bash
./lock_servos.sh start
```

完成紧线后按 `Ctrl+C`，或另开终端执行：

```bash
./lock_servos.sh stop
```

### 3. 手势跟随

```bash
./gesture_follow.sh start
```

在 Ubuntu 浏览器打开 `http://127.0.0.1:8090/`。停止并卸力：

```bash
./gesture_follow.sh stop
```

查看状态：

```bash
./orca_hand.sh status
```

## 首次成品配置

每只新灵巧手都应先执行整手校准。更换摄像头位置或使用者后，还应重新记录视觉张开手、
握拳和拇指闭合姿态。

拇指闭合姿态入口：

```bash
./thumb_pose_capture.sh start
```

然后打开 `http://127.0.0.1:8091/` 完成记录。

## 产品边界

- 当前版本只支持 ORCA Hand V1 左手和 Feetech SCServo。
- 当前安装器只支持 Ubuntu/Debian `x86_64`，不支持 Windows 原生运行。
- VirtualBox 用户必须把摄像头和飞特串口直通给 Ubuntu 虚拟机。
- VirtualBox 用户应使用 `USB 3.0 (xHCI)`；USB 2.0/EHCI 直通曾出现设备可见但无
  视频帧，以及 MJPG 花屏的问题。
- ORCA `orca_core` 源码按 MIT 许可证随仓库发布，详见 `product/LICENSE-ORCA-MIT.txt`。
