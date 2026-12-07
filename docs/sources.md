# 来源与许可

- 设备内核基线：Osilvfe/linux，`77f2f22ff4f924640fb06d8818e22385ea17974a`，内核及派生补丁遵循原 GPL-2.0-only；上游许可证见 [COPYING](https://github.com/Osilvfe/linux/blob/77f2f22ff4f924640fb06d8818e22385ea17974a/COPYING)。Iris 补丁保留作者、签名与上游链接。
- 平板引导、板级配置参考：[Osilvfe/caihong-linux-rootfs](https://github.com/Osilvfe/caihong-linux-rootfs)。其上游默认是 Arch Linux ARM；这里不是上游 Ubuntu 发布，不声称其镜像可替代当前 Ubuntu 双系统。
- VA-API：[radxa-pkg/qcom-va-driver](https://github.com/radxa-pkg/qcom-va-driver/tree/38b59e5ed90dc64520ac550f05f6230e48d9f441)，MIT，构建时按固定提交取得。验收用编译包含 GPU copy，未启用 CDSP/Vulkan VPP。
- 雾凇词库：[iDvel/rime-ice](https://github.com/iDvel/rime-ice/tree/fbcc4a40e88062ec5924df7b302dc4c0e9f45359)，按其许可证从原仓库获取；本包不重传词库，也不包含用户词库数据库。
- Ubuntu、Firefox 和 ChatGPT 从各自正式渠道安装，本包不再分发这些应用的二进制，也不复制原机软件源中的私人设置。
- 原创脚本、安装说明和桌面配置采用 MIT。第三方与内核组件保留各自许可。项目与 OnePlus、Canonical、Mozilla 和 OpenAI 均无隶属关系。
