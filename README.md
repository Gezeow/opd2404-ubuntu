# OPD2404 Ubuntu 适配整合包

一加平板 Pro（OPD2404 / caihong）的 Ubuntu 26.04 arm64 复现工程。把内核补丁、固件导入规则、系统和桌面适配、构建脚本及验收记录放进一套包。**这是源码预览，不是全新验收过的免准备刷机镜像。** 不会自动分区或修改 ColorOS。

## 已有可启动的 Ubuntu

1. 先在平板运行 `bash install.sh check`，核对型号、系统和驱动。
2. 按 [固件与音频](docs/firmware.md) 准备有权使用的厂商文件。然后可用 `sudo bash install.sh system` 安装系统依赖和持久配置。
3. 以普通用户运行 `bash install.sh desktop`。应用菜单新增「ChatGPT 原生显示」及「Firefox 硬解」，不会替换原入口。目标应用需从其正式渠道单独安装。启用屏幕键盘扩展：在 GNOME 50 重新登入后运行 `gnome-extensions enable opd-pogo-osk@local`，不需要此功能则不要启用。
4. 雾凇输入可运行 `bash scripts/setup-rime.sh`；已有不同方案配置则先手动合并，脚本不会覆盖。
5. 时间不准时安装发行版的 `systemd-timesyncd` 并在确认没有替代 NTP 服务后启用同步。若系统因假合盖息屏，核对 logind 已使用本包的 drop-in，在现有 `/etc/UPower/UPower.conf` 的 [UPower] 节修改 `IgnoreLid=true`；不要覆盖文件的其余内容。不要把自动休眠当默认配置。

## 从源码构建

- `bash scripts/make-rootfs.sh ubuntu-resolute-arm64.tar.zst`：在 ARM64 Ubuntu 构建机（已备 `mmdebstrap`、`zstd` 和官方 Ubuntu keyring）生成干净的 GNOME 用户空间。没有默认账户、密码或板级固件，该 tar 不是 Android boot 镜像。
- `bash scripts/build-kernel.sh BUILD_DIR`：从锁定提交构建内核、DTB、模块。构建机需常规 Linux 内核构建依赖（gcc、make、bc、bison、flex、OpenSSL/ELF 开发库；跨编译还需 AArch64 GCC）。输出是一个一致的新内核和模块树，**不能把新 ABI 的模块混装进原内核**。Pogo 蓝牙地址试验补丁仅在显式指定 `WITH_EXPERIMENTAL_POGO=1` 时编入。
- `bash scripts/build-vaapi.sh BUILD_DIR`：在 ARM64 环境用 Meson/Ninja、C++17、libva/libdrm/EGL/GLES/GBM 开发库编译高通 VA-API。管理员核对构建后，把 `qcom_drv_video.so` 安装到 Ubuntu 的标准 `/usr/lib/aarch64-linux-gnu/dri/`，不要覆盖已有内容。Firefox 保持沙箱启用；从「Firefox 硬解」打开。无需改系统默认浏览器。
- 引导需要该板型匹配的 boot/DTB、固件和一条可独立回 ColorOS 的恢复路线。参考 [上游引导工程](https://github.com/Osilvfe/caihong-linux-rootfs)；本包不猜 userdata 边界，不生成或发布私人 GPT、vbmeta 或可直接刷写的镜像。

[安装和回退细节](docs/install.md) · [真机验收范围](docs/hardware-status.md) · [来源与许可](docs/sources.md)
