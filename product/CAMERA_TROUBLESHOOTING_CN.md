# PC 端摄像头说明

## 默认方案

PC 端手势跟随默认使用：

```text
设备：/dev/video0
格式：MJPG
分辨率：320x240
目标帧率：30 FPS
```

低分辨率 MJPG 是当前跟手性更好的默认模式。启动脚本会先执行实际取帧检查；如果
MJPG 在当前摄像头或虚拟机中花屏、条纹或无帧，可手动切换到 YUYV。两种格式都不能
稳定取帧时不会启动跟随服务或给舵机上力。

## 直接运行 Ubuntu

确认摄像头已连接，并查看设备：

```bash
ls -l /dev/video*
v4l2-ctl --list-devices
v4l2-ctl --list-formats-ext -d /dev/video0
```

如果摄像头不是 `/dev/video0`，编辑 `~/orca_hand_control/orca-hand.env`：

```bash
ORCA_CAMERA=/dev/video2
```

## VirtualBox

1. 关闭虚拟机后，在设置中启用 `USB 3.0 (xHCI)`。
2. 启动 Ubuntu，在虚拟机窗口选择 `设备 > USB`，勾选摄像头。
3. 同样勾选 Feetech USB 串口适配器。
4. 不要让 Windows 相机、视频会议或浏览器同时占用该 USB 摄像头。
5. 进入 Ubuntu 后重新执行设备检查。

USB 2.0/EHCI 直通可能出现设备能够枚举，但取不到视频帧的情况。典型内核日志为：

```text
uvcvideo: Failed to resubmit video URB (-1)
```

## 花屏、彩色条纹或画面撕裂

截图中出现上半部分正常、下半部分彩色块或灰色区域，通常表示摄像头的 MJPG 帧在
USB 直通过程中损坏，不是左右手识别或舵机映射错误。按以下顺序检查：

```bash
cd ~/orca_hand_control
./gesture_follow.sh stop
source ./orca_env.sh
"$ORCA_PYTHON" camera_check.py \
  --camera "$ORCA_CAMERA" \
  --width "$ORCA_CAMERA_WIDTH" \
  --height "$ORCA_CAMERA_HEIGHT" \
  --fps "$ORCA_CAMERA_FPS" \
  --pixel-format "$ORCA_CAMERA_PIXEL_FORMAT"
```

必须显示 `Camera OK`。如果检查超时、无法解码或网页仍然花屏：

- 确认 VirtualBox 使用 `USB 3.0 (xHCI)`，重新从 `设备 > USB` 挂载摄像头。
- 拔插摄像头，换用电脑上的另一个 USB 端口或数据线。
- 关闭宿主机可能使用摄像头的软件。
- 使用 `v4l2-ctl --list-formats-ext -d /dev/video0` 确认摄像头支持 MJPG 或 YUYV 320x240。
- 在实体 Ubuntu 电脑上测试，以排除 VirtualBox USB 直通问题。

摄像头检查没有显示 `Camera OK` 前，不要启动舵机跟随。

## 手动调整

编辑 `~/orca_hand_control/orca-hand.env`：

```bash
ORCA_CAMERA=/dev/video0
ORCA_CAMERA_WIDTH=320
ORCA_CAMERA_HEIGHT=240
ORCA_CAMERA_FPS=30
ORCA_CAMERA_PIXEL_FORMAT=MJPG
```

如果 MJPG 不稳定，切换到 YUYV：

```bash
ORCA_CAMERA_PIXEL_FORMAT=YUYV
```

YUYV 的 USB 传输更保守，但在部分 VirtualBox 环境中实际帧率可能较低。修改后重新启动：

```bash
./gesture_follow.sh start
./orca_hand.sh status
```

恢复默认的 MJPG 时，把 `ORCA_CAMERA_PIXEL_FORMAT` 改回 `MJPG`。

状态中的 `last_error` 应为空，并且 `fps` 应持续大于 0。
