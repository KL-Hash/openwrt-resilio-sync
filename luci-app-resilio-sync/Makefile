# LuCI panel for Resilio Sync (legacy Lua CBI panel)

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-resilio-sync
PKG_VERSION:=3.1.2
PKG_RELEASE:=2

PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=Local repackage

LUCI_TITLE:=LuCI support for Resilio Sync
LUCI_DEPENDS:=+resilio-sync

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
