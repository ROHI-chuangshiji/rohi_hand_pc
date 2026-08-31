# ORCA Hand V1 飞特 PC 端使用说明

本文适用于以下产品组合：

- ORCA Hand V1 左手
- Feetech SCServo 17 舵机
- Ubuntu 22.04 或 24.04，`x86_64`
- USB 摄像头
- 直接连接电脑或通过 VirtualBox USB 直通的 Feetech USB 串口适配器

PC 端直接完成摄像头识别和舵机控制，不需要树莓派参与。Windows 原生环境不在本版本支持范围内；使用 Windows 时，应在 Ubuntu 虚拟机中运行本软件。

## 一、安全须知

1. 接拔飞特串口、摄像头或调整拉线前，先关闭舵机电源。
2. 整手校准会让全部 17 个舵机运动到机械限位。启动前清空灵巧手周围空间，并全程观察每个关节。
3. 出现卡滞、异响、拉线过紧、机构碰撞或方向异常时，立即按 `Ctrl+C`，随后切断舵机电源。
4. `lock_servos.sh` 会保持舵机当前位置，手动紧线时不要把手指放入机构夹点。
5. `gesture_follow.sh stop`、`lock_servos.sh stop` 和 `thumb_pose_capture.sh stop` 会尝试释放舵机力矩。软件卸力不确定时，先切断硬件电源。
6. 校准、手动紧线、拇指姿态记录和手势跟随不能同时运行。

## 二、连接电脑和虚拟机

### 直接运行 Ubuntu

将 Feetech USB 串口适配器和 USB 摄像头直接接入运行 Ubuntu 的电脑。关闭舵机电源后完成接线，检查无误再打开舵机电源。

### VirtualBox 运行 Ubuntu

1. 关闭舵机电源，将 Feetech USB 串口适配器和摄像头接到宿主机。
2. 启动 Ubuntu 虚拟机。
3. 在 VirtualBox 虚拟机窗口菜单选择 `设备 > USB`。
4. 勾选 Feetech USB 串口适配器。
5. 勾选 USB 摄像头，或启用 VirtualBox 的摄像头设备功能。
6. 等 Ubuntu 完成设备接管后，再打开舵机电源。

进入 Ubuntu 后检查：

```bash
ls -l /dev/video*
v4l2-ctl --list-devices
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

默认摄像头为 `/dev/video0`。每次重启虚拟机或重新插拔 USB 后，都应确认设备仍然被 Ubuntu 而不是 Windows 宿主机占用。

## 三、一键安装

确保 Ubuntu 可以访问互联网，在普通用户终端执行，不要使用 `sudo` 运行整条命令：

```bash
curl -fsSL https://raw.githubusercontent.com/ROHI-chuangshiji/rohi_hand_pc/v1.0.0/bootstrap.sh \
  | ORCA_REPO_URL=https://github.com/ROHI-chuangshiji/rohi_hand_pc.git \
    ORCA_REF=v1.0.0 bash
```

该命令固定安装正式版本 **V1.0.0**。客户不要把地址中的 `v1.0.0` 改成 `main`；
`main` 分支用于开发，后续正式更新会使用新的 Git Tag 和 Release。

安装器会完成以下工作：

- 下载代码到 `~/orca_hand_control/`
- 安装 Ubuntu / Debian 系统依赖
- 创建 `~/orca_hand_pc/venv/` 虚拟环境
- 从 PyPI 安装 `x86_64` OpenCV / MediaPipe 运行依赖
- 将当前用户加入 `dialout`，允许访问 USB 串口
- 执行不驱动舵机的文件、模块和配置检查

安装完成后，如果提示需要重新登录以启用 `dialout`，执行：

```bash
sudo reboot
```

重启后检查代码目录：

```bash
cd ~/orca_hand_control
./orca_hand.sh status
```

安装器不会自动校准、紧线或启动舵机。

如果不能使用一键命令，也可以分步执行：

```bash
git clone --depth 1 --branch v1.0.0 \
  https://github.com/ROHI-chuangshiji/rohi_hand_pc.git ~/orca_hand_control
cd ~/orca_hand_control
./install.sh
```

## 四、首次配置

每一只新灵巧手建议按下面顺序配置。首次配置时必须连接串口并打开舵机电源。

### 1. 整手舵机校准

```bash
cd ~/orca_hand_control
./calibrate_hand.sh
```

脚本会驱动配置中的 17 个舵机寻找机械限位，并更新：

```text
orca_core/models/v1/orcahand-left/calibration.yaml
```

校准完成前不要离开设备。发生异常时按 `Ctrl+C`，然后切断舵机电源。脚本会在异常退出时尝试恢复校准文件，但机械状态仍需要人工检查。

### 2. 锁定舵机并手动紧线

在一个终端运行：

```bash
cd ~/orca_hand_control
./lock_servos.sh start
```

确认舵机保持当前位置后，手动完成拉线张紧。完成后可以在当前终端按 `Ctrl+C`，也可以另开终端执行：

```bash
cd ~/orca_hand_control
./lock_servos.sh stop
```

停止后会释放舵机力矩。不要在舵机仍保持力矩时拆线或调整结构。

### 3. 记录拇指闭合姿态

只有在更换摄像头位置、灵巧手机构或需要重新定义拇指蜷缩姿态时才需要执行：

```bash
cd ~/orca_hand_control
./thumb_pose_capture.sh start
```

在 Ubuntu 中打开：

```text
http://127.0.0.1:8091/
```

按照页面提示，将灵巧手拇指摆到满意的闭合位置，然后点击页面对应的记录按钮。记录完成后停止服务：

```bash
./thumb_pose_capture.sh stop
```

记录结果保存在：

```text
~/orca_hand_control/thumb_closed_pose.yaml
```

### 4. 启动手势跟随

```bash
cd ~/orca_hand_control
./gesture_follow.sh start
```

在 Ubuntu 中打开：

```text
http://127.0.0.1:8090/
```

当前版本固定识别左手。首次使用或更换使用者时，按照跟随页面中的记录按钮完成需要的视觉姿态记录，例如张开手、握拳和遮挡弯指姿态。记录完成后，保持左手进入摄像头视野即可测试跟随。

## 五、日常操作

### 启动跟随

```bash
cd ~/orca_hand_control
./gesture_follow.sh start
```

浏览器打开 `http://127.0.0.1:8090/`。

### 停止跟随并卸力

```bash
cd ~/orca_hand_control
./gesture_follow.sh stop
```

### 查看状态

```bash
cd ~/orca_hand_control
./gesture_follow.sh status
./lock_servos.sh status
./orca_hand.sh status
```

### 临时手动紧线

```bash
cd ~/orca_hand_control
./lock_servos.sh start
```

紧线结束后：

```bash
./lock_servos.sh stop
```

### 重新记录拇指闭合姿态

```bash
cd ~/orca_hand_control
./thumb_pose_capture.sh start
```

浏览器打开 `http://127.0.0.1:8091/`，记录完成后执行：

```bash
./thumb_pose_capture.sh stop
```

## 六、配置文件

通常不需要修改配置。需要更换摄像头设备时，编辑：

```bash
nano ~/orca_hand_control/orca-hand.env
```

例如：

```bash
ORCA_CAMERA=/dev/video2
```

如果系统中存在多个 Feetech 串口适配器，可以将下面文件中的 `port: auto` 改为实际设备：

```text
~/orca_hand_control/orca_core/models/v1/orcahand-left/config.yaml
```

例如 `/dev/ttyUSB0`。修改前请确认设备确实属于本灵巧手。

重��参数文件：

- `orca_core/models/v1/orcahand-left/calibration.yaml`：舵机限位和行程校准
- `vision_calibration.yaml`：摄像头位置和视觉姿态标定
- `thumb_closed_pose.yaml`：拇指闭合目标姿态
- `orca-hand.env`：摄像头、Python 环境和显示地址设置

## 七、常见问题

### 浏览器页面打不开

先在 Ubuntu 本机检查服务：

```bash
cd ~/orca_hand_control
./gesture_follow.sh status
curl http://127.0.0.1:8090/status
```

如果服务未运行，查看日志：

```bash
tail -n 100 ~/orca_hand_control/pi_hand_service.log
```

确认使用的是 Ubuntu 浏览器中的 `127.0.0.1`。如果从宿主机浏览器访问，应改用 Ubuntu 虚拟机的 IP，并确认虚拟机网络模式允许访问。

### VirtualBox 中找不到摄像头或串口

回到 VirtualBox 菜单 `设备 > USB`，确认设备已勾选并被 Ubuntu 接管，然后在 Ubuntu 中重新执行：

```bash
ls -l /dev/video*
v4l2-ctl --list-devices
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

如果设备仍被 Windows 占用，先关闭宿主机正在使用摄像头或串口的软件，再重新直通。

### 找不到串口或提示权限不足

```bash
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
id -nG
```

如果没有 `dialout`，重新登录或执行 `sudo reboot`。仍无设备时，关闭舵机电源后重新插拔 USB 串口，再检查线缆和 USB 供电。

### 找不到摄像头

```bash
v4l2-ctl --list-devices
ls -l /dev/video*
```

确认摄像头没有被其他程序占用，并在 `orca-hand.env` 中设置正确的 `ORCA_CAMERA`。

### 跟随动作不准确

确认当前摄像头看到的是左手，手掌尽量完整进入画面，手势距离和光线保持稳定。打开 8090 页面重新记录视觉标定姿态；拇指闭合位置不合适时，先停止跟随，再通过 8091 页面重新记录 `thumb_closed_pose.yaml`。

### 启动提示已有控制器运行

只能保留一个控制器访问舵机。分别检查：

```bash
./gesture_follow.sh status
./lock_servos.sh status
./thumb_pose_capture.sh status
```

按对应的 `stop` 命令结束其他服务后再启动目标功能。无法确认舵机状态时，先切断舵机电源。

## 八、日志和支持信息

跟随日志：

```text
~/orca_hand_control/pi_hand_service.log
```

视觉诊断记录：

```text
~/orca_hand_control/vision_diagnostics.jsonl
```

反馈问题时，请一并提供运行命令、终端报错、上述日志相关片段、摄像头设备名和串口设备名；不要提供密码、私钥或包含凭据的文件。
