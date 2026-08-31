# ROHI Hand PC V1.0.0

首个面向客户的 Ubuntu PC / Ubuntu 虚拟机正式版本。

## 发布内容

- 支持 ORCA Hand V1 左手和 Feetech SCServo 17 舵机。
- 提供整手舵机校准、锁定舵机手动紧线和左手手势跟随脚本。
- 支持 Ubuntu 22.04/24.04 x86_64 一键安装。
- 默认使用 MJPG 摄像头模式，并保留 YUYV 花屏兼容通道。
- 包含摄像头取帧检查、网页预览、视觉标定和拇指闭合姿态记录。

## 安装

```bash
curl -fsSL https://raw.githubusercontent.com/ROHI-chuangshiji/rohi_hand_pc/v1.0.0/bootstrap.sh \
  | ORCA_REPO_URL=https://github.com/ROHI-chuangshiji/rohi_hand_pc.git \
    ORCA_REF=v1.0.0 bash
```

安装器不会自动校准、紧线或启动舵机。首次使用请按 `USER_GUIDE_CN.md` 操作。
