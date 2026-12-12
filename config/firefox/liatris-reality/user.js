// Firefox profile "liatris-reality": every request goes through liatris (Xray
// Reality) via the local Xray SOCKS port, so the whole session comes from one
// US IP. The daily profile is untouched and stays direct.
//
// Setup (once):
//   1. In Firefox's toolbar profile menu: New profile, named liatris-reality.
//      (firefox -CreateProfile puts it in a separate profile group that the
//      menu does not show.)
//   2. Find its folder: about:profiles in that window, "Root Directory" (the
//      folder is named "<random>.Profile N", not after the profile), then
//      ln -s ~/dotfiles/config/firefox/liatris-reality/user.js "<that folder>/user.js"
//   3. Restart that profile. Open it from the profile menu.
//   4. Xray client config: run ansible-playbook xray-client.yml on liatris, copy
//      the JSON it prints, then on the Mac:
//        pbpaste > /opt/homebrew/etc/xray/config.json
//        chmod 600 /opt/homebrew/etc/xray/config.json && brew services start xray
//
// Firefox copies these into prefs.js at every start, so edits here win over
// changes made in Settings.

// Manual proxy: SOCKS5 on the local Xray service (brew services start xray)
user_pref("network.proxy.type", 1);
user_pref("network.proxy.socks", "127.0.0.1");
user_pref("network.proxy.socks_port", 10808);
user_pref("network.proxy.socks_version", 5);
// Except add-ons: addons.mozilla.org refuses datacenter IPs like liatris's
// (406/409), which would break installing and updating extensions.
user_pref("network.proxy.no_proxies_on", "addons.mozilla.org, .addons.mozilla.org");

// Resolve names at liatris, not through the local network's DNS
user_pref("network.proxy.socks_remote_dns", true);
user_pref("network.trr.mode", 5);

// Never fall back to a direct connection when Xray is not running; pages fail
// to load instead of silently showing the real IP
user_pref("network.proxy.failover_direct", false);

// WebRTC can reveal the real IP outside the proxy; keep it on the proxy path
user_pref("media.peerconnection.ice.proxy_only_if_behind_proxy", true);
user_pref("media.peerconnection.ice.default_address_only", true);
