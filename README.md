# Resilio Sync — OpenWrt/iStoreOS SDK 标准包（x86_64 / aarch64_generic）

把 Resilio Sync 官方 Linux 二进制封装成可在 OpenWrt SDK 里复现编译的三个 apk 包：
核心服务包 + LuCI 面板包 + 中文翻译包。已在本机 OpenWrt SDK 25.12.6（musl, apk-tools v3）分别为
x86/64（`x86_64`）与 armsr/armv8（`aarch64_generic`，ARMv8 / aarch64）编译通过。

## 包结构（标准三件套）

| 包 | 内容 | 架构 | 依赖 |
| --- | --- | --- | --- |
| `resilio-sync` | 官方 `rslsync` 二进制、自带 glibc loader 与运行库、procd 服务、UCI 配置、配置生成/状态探测脚本 | `x86_64` / `aarch64_generic`（按目标架构取对应资产） | libc（glibc 已随包捆绑，不依赖系统 glibc） |
| `luci-app-resilio-sync` | LuCI 面板（Legacy Lua CBI：控制器 + 表单 + 状态页），源码文案为英文 msgid | all（noarch） | `resilio-sync`、`luci-lua-runtime`（传递 luci-base、lua 库） |
| `luci-i18n-resilio-sync-zh-cn` | 简体中文翻译目录（`resilio-sync.zh-cn.lmo` + 语言注册 uci-defaults） | all（noarch） | `luci-app-resilio-sync` |

> 面板包与翻译包为架构无关（noarch），两个架构可直接共用；只有核心包内含原生二进制与私有 glibc 运行库，需按架构分别打包。

## 目录结构

```
openwrt-resilio-sync/
├── resilio-sync/                        # 核心包
│   ├── Makefile                         # 按 ARCH 条件选择 assets/$(RES_ARCH)
│   └── files/
│       ├── assets/
│       │   ├── x86_64/                  # x86-64 资产（rslsync / glibc 不入库，见「厂商资产溯源」）
│       │   │   ├── rslsync              # 官方 x86-64 二进制（不入库）
│       │   │   ├── rslsync.sh            # 包装脚本（ld-linux-x86-64.so.2）
│       │   │   └── glibc/               # x86-64 glibc loader + 运行库（不入库）
│       │   └── aarch64_generic/         # ARMv8 资产（同上，不入库）
│       │       ├── rslsync              # 官方 ARM aarch64 二进制（不入库）
│       │       ├── rslsync.sh            # 包装脚本（ld-linux-aarch64.so.1）
│       │       └── glibc/               # arm64 glibc loader + 运行库（不入库）
│       ├── etc/config/resilio-sync       # UCI 默认配置
│       ├── etc/init.d/resilio-sync       # procd 启动脚本（不触碰防火墙）
│       ├── etc/resilio-sync/sync.conf    # 静态示例配置（启动时由脚本覆盖生成）
│       ├── etc/uci-defaults/40_resilio-sync
│       └── usr/libexec/resilio-sync/{generate-config,status}
├── luci-app-resilio-sync/               # 面板包（luci.mk 自动拆分 i18n）
│   ├── Makefile
│   ├── luasrc/
│   │   ├── controller/resilio-sync.lua
│   │   ├── model/cbi/resilio-sync/main.lua
│   │   └── view/cbi/resilio-sync_status.htm
│   └── po/
│       └── zh_Hans/
│           └── resilio-sync.po          # 简体中文翻译（msgid 英文 → msgstr 中文）
├── scripts/prepare-vendor.sh             # 厂商资产就位检查（缺失时给出溯源说明并退出）
├── .github/workflows/build.yml            # 云端矩阵编译（x86_64 / aarch64_generic）并发布 Release
└── README.md
```

成品 `.apk` 不入库：按架构归档在本仓库 **Releases** 页面的附件中（核心包 + 面板包 + 中文翻译包三件套）。

## 双架构资产选型

- 核心包 `Makefile` 在 `include package.mk` 前判断：`ARCH=aarch64` 时 `RES_ARCH=aarch64_generic`，否则 `RES_ARCH=x86_64`；install 块从 `files/assets/$(RES_ARCH)/` 复制二进制、包装脚本与 glibc 目录。
- 架构归属：OpenWrt 25.12 通用 ARMv8 目标为 `armsr/armv8`，其 `ARCH:=aarch64`，CPU_TYPE 回退 `generic`，最终包架构名即 `aarch64_generic`（与 releases 站点 `packages/aarch64_generic/` 目录一致）。
- `DEPENDS:=@(TARGET_x86_64||TARGET_armsr)`：x86 SDK 命中 `TARGET_x86_64`，arm SDK 命中 `TARGET_armsr`。
- `glibc/libcrypt.so.1` 不随源码存放，由 Makefile 的 `$(LN) libcrypt.so.1.1.0 .../libcrypt.so.1` 在打包时生成软链。

## 厂商资产溯源

`rslsync` 与 glibc 运行库属于上游专有/系统资产，**不随源码入库**；复编前需按下表装配到
`resilio-sync/files/assets/<arch>/`，`scripts/prepare-vendor.sh` 会做就位检查，缺失时退出并提示来源。

| 资产 | x86_64 | aarch64_generic | 来源 |
| --- | --- | --- | --- |
| `rslsync` | amd64 二进制 | arm64 二进制 | Resilio 官方 Debian 包 `resilio-sync_3.1.2.1076-1_<amd64\|arm64>.deb`，解包 `/usr/bin/rslsync` |
| `glibc/` | `ld-linux-x86-64.so.2`、`libc.so.6`、`libcrypt.so.1.1.0`、`libgcc_s.so.1`、`libdl.so.2`、`libm.so.6`、`libpthread.so.0`、`librt.so.1` | `ld-linux-aarch64.so.1` + 同名其余库 | Ubuntu 24.04 (noble) ports：libc6 2.39、libxcrypt(libcrypt1) 4.4.36、libgcc-s1 14.2.0；两架构同源同版本 |
| `rslsync.sh` | 包装脚本，用私有 `--library-path` 加载 `glibc/` | 同左 | 本仓库源码（随包入库） |

> 专有二进制再分发需遵守 Resilio 许可协议；本仓库仅作自用封装，不附带对上游资产的任何授权。

## 翻译包机制

- 面板 Lua/模板里的用户可见文案统一写成英文 `msgid`（`translate("Device name")`），不再把中文硬编码进代码。
- `po/zh_Hans/resilio-sync.po` 里逐条给出 `msgid` → `msgstr` 中文译文，共 49 条。
- `luci.mk` 编译面板包时，按 `po/<lang>/*.po` 自动生成对应的 `luci-i18n-<basename>-<lang>` 包：用 SDK 自带的 `po2lmo` 把 po 编成 `/usr/lib/lua/luci/i18n/resilio-sync.zh-cn.lmo`，并写入 `uci-defaults` 注册简体中文语言。
- 翻译包版本号由 `luci.mk` 按 po 文件时间戳自动派生（非 git 仓库），形如 `0.261217.09410`，与官方 feed 翻译包版本规则一致。

**新增其他语言**：在 `po/<lang>/` 下新增同名 `.po`（语言代码对照见 `feeds/luci/luci.mk` 的 `LUCI_LANG.*`），重后面板包即自动多出一个对应 i18n 包，无需改 Makefile。

## 在 SDK 中重新编译

所需 OpenWrt 25.12.6 SDK：

- x86_64：target `x86/64`，SDK 包 `openwrt-sdk-25.12.6-x86-64_gcc-14.3.0_musl.Linux-x86_64.tar.zst`
- aarch64_generic：target `armsr/armv8`，SDK 包 `openwrt-sdk-25.12.6-armsr-armv8_gcc-14.3.0_musl.Linux-x86_64.tar.zst`

```bash
# 1. 厂商资产就位检查（rslsync / glibc 缺失时退出并提示来源，见「厂商资产溯源」）
bash scripts/prepare-vendor.sh x86_64          # 或 aarch64_generic

# 2. 解压 SDK，把两个包目录拷进 SDK 的 package/（两套 SDK 源码树相同，assets 内按架构自选）
cp -r resilio-sync luci-app-resilio-sync <SDK>/package/
cd <SDK>

# 3. 首次使用先拉取 feeds（面板包依赖 luci-base/host 提供的 po2lmo 等主机工具）
./scripts/feeds update -a
./scripts/feeds install luci-base luci-lua-runtime

# 4. 编译（先核心；面板包编译时会同时产出面板 apk 和中文翻译 apk）
make package/resilio-sync/compile -j"$(nproc)" V=s
make package/luci-app-resilio-sync/compile -j"$(nproc)" V=s

# 5. 产物位置
ls bin/packages/x86_64/base/*resilio*          # x86 SDK
ls bin/packages/aarch64_generic/base/*resilio* # arm SDK
```

如需作为软件源发布，再执行 `make package/index` 生成 apk 索引。云端复编见
`.github/workflows/build.yml`：推送 `v*` 标签或手动触发 workflow_dispatch，矩阵自动拉取对应 SDK、
校验厂商资产、编译并把三件套 apk 上传到 Release。

> 注意：`rslsync` 与 glibc 运行库不入库，干净 clone 的 CI 环境会在「Verify vendor assets」步骤
> 按 `scripts/prepare-vendor.sh` 的溯源说明中止；需先按「厂商资产溯源」把资产装配到
> `resilio-sync/files/assets/<arch>/`，云端复编才能继续。

## 安装到路由器（apk 系统，25.12/iStoreOS）

按依赖顺序安装：核心 → 面板 → 翻译包。自打包未签名，命令行需加 `--allow-untrusted`；
请按路由器架构选择 Releases 附件中 `x86_64/` 或 `aarch64_generic/` 下的核心包，面板/翻译包两架构通用。

```sh
apk add --allow-untrusted resilio-sync-3.1.2-r3.apk
apk add --allow-untrusted luci-app-resilio-sync-3.1.2-r2.apk
apk add --allow-untrusted luci-i18n-resilio-sync-zh-cn-*.apk
```

> 面板包会自动从软件源拉取 `luci-lua-runtime` 及其 Lua 依赖；若 LuCI「上传软件包」拦截未签名包，可改用上面的命令行方式安装。安装后刷新 LuCI 浏览器页面即可在菜单看到入口。

安装后：
- LuCI 面板：`http://<路由器IP>/cgi-bin/luci/admin/services/resilio-sync`
- Resilio 原生 WebUI：`http://<路由器IP>:8899/gui/`（默认账号 `admin` / `admin`，登录后请尽快修改）
- P2P 同步端口：`55566`（TCP/UDP）

## 卸载

按反向顺序：翻译包 → 面板 → 核心（apk-tools v3 卸载命令为 `apk del`）：

```sh
apk del luci-i18n-resilio-sync-zh-cn luci-app-resilio-sync resilio-sync
```

核心包的 `prerm` 只停止/禁用服务，不触碰防火墙；UCI 配置文件保留在 `/etc/config/resilio-sync`，如需彻底清除手动删除即可。

## 面板字段 ↔ UCI 配置

面板共 25 个配置项，由 `usr/libexec/resilio-sync/generate-config` 在服务启动时根据 UCI 生成 `sync.conf`：

- 基础：`enabled` `device_name` `user` `group` `storage` `sync_root` `downloads` `config` `webui_port` `webui_user` `webui_pass` `sync_port`
- 网络：`use_relay` `use_tracker` `search_lan` `use_upnp` `lan_encrypt` `known_hosts`
- 限速/归档：`use_sync_trash` `sync_trash_ttl` `download_limit` `upload_limit` `folder_rescan_interval` `log_size`

文件夹密钥、对等节点与文件传输仍在 Resilio 原生 WebUI 中管理。

## 版本记录

### 多架构适配（r3 核心 / r2 面板，当前版本）

- **新增 aarch64_generic 支持**：源码树重构为 `files/assets/<arch>/` 双架构资产目录，Makefile 按 `ARCH` 条件选包；补齐官方 arm64 `rslsync` 二进制与 Ubuntu 24.04 ports 同源 glibc 运行库（glibc 2.39）。
- 已在 armsr/armv8 SDK 复编三件套并校验：核心包 `arch=aarch64_generic`、内嵌 ARM aarch64 ELF、arm64 loader 与 `libcrypt.so.1` 软链完整；面板/翻译包为 noarch，lmo 译文与 x86 包逐字节一致。
- x86_64 同步回归复编，确认资产重构未破坏 x86 产物。

### v3（r3 核心 / r2 面板）

- **彻底移除包内防火墙管理**：测试机在安装/启动路径触发 `fw4 reload` 时 nft 进入 D 态，占住内核事务锁后连只读 `nft list` 也排队堵死，apk 事务被拖挂、LuCI 前端收到空响应报 `Unexpected end of JSON input`。v3 从 init 脚本、`prerm`、UCI 默认配置、面板表单与翻译条目中整体删除防火墙开关与规则写入逻辑，安装/启动/卸载路径不再调用任何 firewall reload，从根上消除该阻塞。
- **访问口径**：包不写防火墙规则。局域网内访问本服务走 LAN 区默认 ACCEPT 输入策略即可；如需对 WAN 暴露端口，需在 LuCI 防火墙页手动配置端口转发/放行规则。
- 面板同步删除「Allow LAN ports in firewall」开关，po 条目由 50 条收敛为 49 条。

### r2（历史版本）

- **协议字段修正**：P2P 放行规则 `proto` 由非法写法 `tcp udp` 改为 fw4 规范值 `tcpudp`（渲染为 tcp、udp 两条独立规则）。
- **防火墙刷新后台化**：服务启动和卸载脚本里的 `firewall reload` 改为 `setsid` 后台脱离执行；postinst 只做 `enable` + `start`。该版本仍会写入防火墙规则，在部分机器上仍可能触发 fw4/nft 阻塞，已被 v3 取代。

## 限制与注意事项

- **已适配架构**：`x86_64`（x86/64）与 `aarch64_generic`（armsr/armv8，ARMv8）。其他架构（如 armhf/arm7、mips）需另取对应官方二进制与 glibc 运行库，并在 `assets/` 下补同名目录、在 Makefile 条件分支里登记。
- **glibc 隔离运行**：官方二进制是 glibc 链接，OpenWrt 是 musl；本包把 glibc loader 和库放在 `/usr/lib/resilio-sync/glibc/` 私有目录，由 `usr/bin/rslsync` 包装脚本用 `--library-path` 指定，不在系统层安装 glibc。
- **闭源许可**：Resilio Sync 为专有软件，本包仅作自用封装；公开发布或转分发需遵守其许可协议。
- 面板为 Legacy Lua CBI 实现，依赖 `luci-lua-runtime`；在纯 JS/ucode 的 LuCI 环境中若无 Lua 运行时，面板无法加载。
- 翻译只覆盖本面板自身文案；LuCI 框架自带界面文案由 `luci-i18n-base-zh-cn` 等官方翻译包提供。
- 打包过程中 OpenWrt 的 rstrip 只会剥离调试符号，不影响二进制运行。
- arm64 真机验证待补：当前两台测试机均为 x86_64，arm64 包已在 SDK 内完成架构/资产/依赖静态校验，尚未在真实 ARMv8 路由器上装机运行。

## 与旧离线方案的关系

此前的交付形态是 `rootfs.tar.gz + install.sh` 离线脚本（apk/opkg 通用，但不进包管理）。本目录是同一套素材的 SDK 标准包形态：文件路径、脚本逻辑、面板功能与旧版一致，区别只是由 SDK 按包规范生成带元信息、依赖记录和安装/卸载钩子的 `.apk`，并按标准惯例把中文译文拆成独立 i18n 包。
