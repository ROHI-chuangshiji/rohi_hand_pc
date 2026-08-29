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
curl -fsSL https://raw.githubusercontent.com/ROHI-chuangshiji/rohi_hand_pc/main/bootstrap.sh | bash
```

安装器会下载本仓库到 `~/orca_hand_control/`，创建 `~/orca_hand_pc/venv/`，安装 Ubuntu
系统包和 x86_64 OpenCV/MediaPipe 依赖，并运行不会驱动舵机的完整性检查。安装器不会自动
校准、张紧或启动舵机。

也可以手动安装：

```bash
git clone https://github.com/ROHI-chuangshiji/rohi_hand_pc.git ~/orca_hand_control
cd ~/orca_hand_control
./install.sh
```

## VirtualBox 硬件连接

在虚拟机窗口菜单选择 `设备 > USB`，勾选 Feetech USB 串口适配器。USB 摄像头也应勾选
对应设备；使用 VirtualBox 摄像头功能时，确认 Ubuntu 中出现视频设备。

进入 Ubuntu 后检查：

```bash
ls -l /dev/video*
v4l2-ctl --list-devices
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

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
- ORCA `orca_core` 源码按 MIT 许可证随仓库发布，详见 `product/LICENSE-ORCA-MIT.txt`。
