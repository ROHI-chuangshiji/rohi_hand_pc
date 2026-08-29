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
curl -fsSL https://raw.githubusercontent.com/ROHI-chuangshiji/rohi_hand_pc/main/bootstrap.sh | bash
```

安装后如提示加入 `dialout`，重启 Ubuntu。日常命令：

```bash
cd ~/orca_hand_control
./calibrate_hand.sh
./lock_servos.sh start
./gesture_follow.sh start
```

跟随页面为 `http://127.0.0.1:8090/`，拇指姿态记录页面为
`http://127.0.0.1:8091/`。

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
