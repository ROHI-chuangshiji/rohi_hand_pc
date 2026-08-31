# ORCA Hand V1 飞特 Ubuntu 电脑端产品包

本仓库只面向 Ubuntu 电脑或 Ubuntu 虚拟机，不包含树莓派安装器和 aarch64 依赖。摄像头与
Feetech USB 串口都直接连接电脑，树莓派不参与运行。

## 发布内容

- `orca_core/`：ORCA 控制抽象和本地飞特适配源码
- `hand_vision/`、`pi_hand_service.py`：摄像头识别、姿态映射和网页预览
- `calibrate_hand.sh`：整手 17 个舵机机械限位校准
- `lock_servos.sh`：保持当前位置，供人工张紧拉线
- `gesture_follow.sh`：启动左手摄像头跟随
- `thumb_pose_capture.sh`：拇指闭合姿态现场记录
- `bootstrap.sh`、`install.sh`：Ubuntu x86_64 一键安装入口

## 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/ROHI-chuangshiji/rohi_hand_pc/v1.0.0/bootstrap.sh \
  | ORCA_REPO_URL=https://github.com/ROHI-chuangshiji/rohi_hand_pc.git \
    ORCA_REF=v1.0.0 bash
```

正式版本为 **V1.0.0**，对应 Git Tag `v1.0.0`。客户安装只使用 Release/Tag；
`main` 分支保留给开发和下一版本验证。

安装后如提示加入 `dialout`，重启 Ubuntu。日常命令：

```bash
cd ~/orca_hand_control
./calibrate_hand.sh
./lock_servos.sh start
./gesture_follow.sh start
```

跟随页面为 `http://127.0.0.1:8090/`，拇指姿态记录页面为
`http://127.0.0.1:8091/`。

## 摄像头说明

默认摄像头配置为 `MJPG 320x240@30`，这是当前跟手性更好的模式。启动脚本会先验证
实际视频帧；如果当前摄像头或虚拟机的 MJPG 不稳定，可在配置中切换到 YUYV。低分辨率
配置用于降低虚拟机 USB 直通出现花屏、彩色条纹和卡帧的概率。

VirtualBox 必须使用 `USB 3.0 (xHCI)`，并在 `设备 > USB` 中重新勾选摄像头和 Feetech
串口。Ubuntu 中应能看到：

```bash
ls -l /dev/video*
v4l2-ctl --list-devices
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

常见摄像头问题检查（使用与正式服务相同的 OpenCV 取帧流程）：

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

必须显示 `Camera OK`。如果网页出现花屏或条纹，先停止跟随，重新拔插摄像头并重新执行
上述检查。若 VirtualBox 仍无法稳定解码，应改用实体 Ubuntu 电脑，或更换 USB 端口、
数据线和摄像头。不要在摄像头检查失败时启动舵机跟随。

可在 `orca-hand.env` 中调整 `ORCA_CAMERA`、`ORCA_CAMERA_WIDTH`、
`ORCA_CAMERA_HEIGHT`、`ORCA_CAMERA_FPS` 和 `ORCA_CAMERA_PIXEL_FORMAT`。默认格式是
`MJPG`；如果 MJPG 花屏、条纹或无帧，将 `ORCA_CAMERA_PIXEL_FORMAT` 改为 `YUYV`，
然后重新启动服务。YUYV 传输更保守，但在部分虚拟机中帧率会降低；恢复默认配置时改回
`MJPG`。

## 设备要求

- Ubuntu 22.04/24.04、x86_64
- 摄像头设备，默认 `/dev/video0`
- Feetech USB 串口，默认自动识别
- VirtualBox 中已完成摄像头和串口 USB 直通

## 标定数据

`orca_core/models/v1/orcahand-left/calibration.yaml`、`vision_calibration.yaml` 和
`thumb_closed_pose.yaml` 都与具体成品或用户有关。新成品应重新校准，并备份现场数据。

## 许可和上游

`orca_core` 来源于 [ORCA orca_core](https://github.com/orcahand/orca_core)，按 MIT 许可证
随本仓库发布。具体声明见 `LICENSE-ORCA-MIT.txt` 和
`orca_core-upstream-pyproject.toml`。
