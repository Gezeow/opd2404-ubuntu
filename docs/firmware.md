# 固件与音频

本包不再分发 Android OTA、厂商固件、校准二进制或原机备份。只从你有权使用、型号与板型确切匹配的来源提取。可参考 [Caihong 上游的 firmware 目录](https://github.com/Osilvfe/caihong-linux-rootfs/tree/main/firmware) 和上游的固件许可/提取说明；不要套用其他平板的文件。

把已提取的文件放成 overlay 路径：

- 触摸：`novatek/DT-novatek-nt36532.bin`，配合 `nt36532e_ts`。
- 内置音频：`awinic/caihong-aw88261-acf.bin`、`awinic/caihong-aw88261-speaker-cal.bin`、`qcom/sm8650/SM8650-MTP-tplg.bin`。
- ADSP/视频：`qcom/sm8650/Oneplus/caihong/adsp.mbn` 及匹配分段、`adsp_dtb.*`、`vpu33_4v.mbn`。

先运行 `python3 scripts/import-firmware.py SOURCE TARGET` 看清单，加 `--apply` 才复制。不会覆盖不同文件。对实际系统导入前，独立核对来源、版本和校验值。不要分享由你的单台设备导出的校准或密钥。

Ubuntu 的通用 SM8650-MTP UCM 路由不等于蔡虹板的扬声器路由。请按 [上游 rootfs 的音频配置](https://github.com/Osilvfe/caihong-linux-rootfs/tree/main/rootfs) 引入板级 UCM，保留发行版原路由，升级后复核。现有真机已验证扬声器；麦克风只识别，未录音验证。禁止把不匹配的功放/扬声器配置硬套；不要从本项目推断安全音量上限。
