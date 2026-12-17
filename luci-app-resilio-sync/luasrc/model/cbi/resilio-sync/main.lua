m = Map("resilio-sync", translate("Resilio Sync Service"),
	translate("Service status, startup and storage paths. Folder keys, peers and file transfers are managed in the Resilio native WebUI after the service starts."))

status = m:section(SimpleSection, translate("Service status"))
status.template = "cbi/resilio-sync_status"

basic = m:section(TypedSection, "resilio", translate("Startup and basic settings"))
basic.class = "resilio-section resilio-basic"
basic.anonymous = true
basic.addremove = false

e = basic:option(Flag, "enabled", translate("Start service on boot"))
e.rmempty = false

dn = basic:option(Value, "device_name", translate("Device name"))
dn.rmempty = false

u = basic:option(Value, "user", translate("Run as user"))
u.default = "root"
u.rmempty = false

g = basic:option(Value, "group", translate("Run as group"))
g.default = "root"
g.rmempty = false

p = basic:option(Value, "storage", translate("Storage / metadata directory"))
p.default = "/mnt/mmc1-4/resilio-sync/storage"
p.rmempty = false

r = basic:option(Value, "sync_root", translate("Sync root directory"))
r.default = "/mnt/mmc1-4/resilio-sync/sync"
r.rmempty = false

d = basic:option(Value, "downloads", translate("Download / cache directory"))
d.default = "/mnt/mmc1-4/resilio-sync/downloads"
d.rmempty = false

c = basic:option(Value, "config", translate("Resilio configuration file"))
c.default = "/etc/resilio-sync/sync.conf"
c.rmempty = false

n = basic:option(Value, "webui_port", translate("WebUI port"))
n.datatype = "port"
n.default = "8899"
n.rmempty = false

wu = basic:option(Value, "webui_user", translate("WebUI username"))
wu.default = "admin"
wu.rmempty = false

wp = basic:option(Value, "webui_pass", translate("WebUI password"))
wp.password = true
wp.default = "admin"
wp.rmempty = false

sp = basic:option(Value, "sync_port", translate("Sync port"))
sp.datatype = "port"
sp.default = "55566"
sp.rmempty = false

net = m:section(TypedSection, "resilio", translate("Discovery and relay"))
net.class = "resilio-section resilio-net"
net.anonymous = true
net.addremove = false

relay = net:option(Flag, "use_relay", translate("Use relay server"))
relay.default = "1"
relay.rmempty = false

tracker = net:option(Flag, "use_tracker", translate("Use tracker server"))
tracker.default = "1"
tracker.rmempty = false

lan = net:option(Flag, "search_lan", translate("Search LAN peers"))
lan.default = "1"
lan.rmempty = false

upnp = net:option(Flag, "use_upnp", translate("Use UPnP port mapping"))
upnp.default = "0"
upnp.rmempty = false

le = net:option(Flag, "lan_encrypt", translate("Encrypt LAN traffic"))
le.default = "1"
le.rmempty = false

hosts = net:option(DynamicList, "known_hosts", translate("Known hosts"), translate("Manually add peer addresses, one per line: host:port."))

limits = m:section(TypedSection, "resilio", translate("Sync storage and limits"))
limits.class = "resilio-section resilio-limits"
limits.anonymous = true
limits.addremove = false

trash = limits:option(Flag, "use_sync_trash", translate("Keep deleted files in sync trash"))
trash.default = "1"
trash.rmempty = false

ttl = limits:option(Value, "sync_trash_ttl", translate("Sync trash retention (days)"))
ttl.datatype = "uinteger"
ttl.default = "30"
ttl.rmempty = false

dl = limits:option(Value, "download_limit", translate("Download limit (KB/s)"), translate("0 means unlimited."))
dl.datatype = "uinteger"
dl.default = "0"
dl.rmempty = false

ul = limits:option(Value, "upload_limit", translate("Upload limit (KB/s)"), translate("0 means unlimited."))
ul.datatype = "uinteger"
ul.default = "0"
ul.rmempty = false

rescan = limits:option(Value, "folder_rescan_interval", translate("Folder rescan interval (seconds)"))
rescan.datatype = "uinteger"
rescan.default = "600"
rescan.rmempty = false

logsize = limits:option(Value, "log_size", translate("Log size (MB)"))
logsize.datatype = "uinteger"
logsize.default = "10"
logsize.rmempty = false

return m
