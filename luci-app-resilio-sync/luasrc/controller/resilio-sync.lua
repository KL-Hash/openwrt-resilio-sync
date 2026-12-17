module("luci.controller.resilio-sync", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/resilio-sync") then
		return
	end

	entry({"admin", "services", "resilio-sync"},
		cbi("resilio-sync/main"),
		_("Resilio Sync"), 60).dependent = false

	entry({"admin", "services", "resilio-sync", "status"},
		call("action_status")).leaf = true

	entry({"admin", "services", "resilio-sync", "start"},
		call("action_start")).leaf = true

	entry({"admin", "services", "resilio-sync", "stop"},
		call("action_stop")).leaf = true

	entry({"admin", "services", "resilio-sync", "restart"},
		call("action_restart")).leaf = true
end

function action_status()
	local sys = require "luci.sys"
	local uci = require "luci.model.uci".cursor()
	local out = sys.exec("/usr/libexec/resilio-sync/status") or ""
	local running = out:find('"running":true') ~= nil
	local webui_port = uci:get("resilio-sync", "main", "webui_port") or "8899"
	if not tonumber(webui_port) then
		webui_port = "8899"
	end
	luci.http.prepare_content("application/json")
	luci.http.write_json({ running = running, raw = out, webui_port = webui_port })
end

function run_init(action)
	local sys = require "luci.sys"
	sys.exec("/etc/init.d/resilio-sync " .. action)
end

function action_start()
	run_init("start")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "resilio-sync"))
end

function action_stop()
	run_init("stop")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "resilio-sync"))
end

function action_restart()
	run_init("restart")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "resilio-sync"))
end
