# Resilio Sync — native OpenWrt/iStoreOS package (x86_64 / aarch64_generic)
# Repackaged from the official glibc-linked rslsync binary. The glibc loader
# and runtime libraries are bundled under /usr/lib/resilio-sync/glibc so the
# client runs on musl-based OpenWrt without installing a system glibc.

include $(TOPDIR)/rules.mk

PKG_NAME:=resilio-sync
PKG_VERSION:=3.1.2
PKG_RELEASE:=3

PKG_LICENSE:=Proprietary
PKG_MAINTAINER:=Local repackage

# 按目标架构选择对应的官方二进制与私有 glibc 运行库
ifeq ($(ARCH),aarch64)
  RES_ARCH:=aarch64_generic
else
  RES_ARCH:=x86_64
endif

include $(INCLUDE_DIR)/package.mk

define Package/resilio-sync
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Resilio Sync P2P file synchronization
  URL:=https://www.resilio.com/
  DEPENDS:=@(TARGET_x86_64||TARGET_armsr)
endef

define Package/resilio-sync/description
  Resilio Sync client repackaged for OpenWrt/iStoreOS (x86_64 / aarch64_generic).
  Bundled glibc loader and runtime libraries, procd service and UCI config.
  The LuCI administration panel is provided by luci-app-resilio-sync.
endef

define Package/resilio-sync/conffiles
/etc/config/resilio-sync
/etc/resilio-sync/sync.conf
endef

define Build/Prepare
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/resilio-sync/install
	$(INSTALL_DIR) $(1)/etc/config $(1)/etc/init.d $(1)/etc/resilio-sync $(1)/etc/uci-defaults
	$(INSTALL_DIR) $(1)/usr/bin $(1)/usr/lib/resilio-sync/glibc $(1)/usr/libexec/resilio-sync
	$(INSTALL_DATA) ./files/etc/config/resilio-sync $(1)/etc/config/
	$(INSTALL_BIN) ./files/etc/init.d/resilio-sync $(1)/etc/init.d/
	$(INSTALL_DATA) ./files/etc/resilio-sync/sync.conf $(1)/etc/resilio-sync/
	$(INSTALL_BIN) ./files/etc/uci-defaults/40_resilio-sync $(1)/etc/uci-defaults/
	$(INSTALL_BIN) ./files/assets/$(RES_ARCH)/rslsync $(1)/usr/lib/resilio-sync/
	$(INSTALL_BIN) ./files/assets/$(RES_ARCH)/rslsync.sh $(1)/usr/bin/rslsync
	$(CP) ./files/assets/$(RES_ARCH)/glibc/. $(1)/usr/lib/resilio-sync/glibc/
	$(LN) libcrypt.so.1.1.0 $(1)/usr/lib/resilio-sync/glibc/libcrypt.so.1
	$(INSTALL_BIN) ./files/usr/libexec/resilio-sync/generate-config $(1)/usr/libexec/resilio-sync/
	$(INSTALL_BIN) ./files/usr/libexec/resilio-sync/status $(1)/usr/libexec/resilio-sync/
endef

define Package/resilio-sync/postinst
#!/bin/sh
[ -n "${IPKG_INSTROOT:-}" ] && exit 0
/etc/init.d/resilio-sync enable
/etc/init.d/resilio-sync start
exit 0
endef

define Package/resilio-sync/prerm
#!/bin/sh
[ -n "${IPKG_INSTROOT:-}" ] && exit 0
/etc/init.d/resilio-sync stop 2>/dev/null || true
/etc/init.d/resilio-sync disable 2>/dev/null || true
exit 0
endef

$(eval $(call BuildPackage,resilio-sync))
