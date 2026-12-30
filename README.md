# BloodVPN

An ultra-fast, lightweight (**~1.15 MB** native binary, **~5.6 MB** RAM) and 100% open-source P2P mesh & Virtual LAN VPN for **Minecraft and any LAN game**, written in the **[Blood](https://github.com/anomalyco/blood)** systems programming language (`v0.0.26`).

Inspired by **[Tailscale](https://github.com/tailscale/tailscale)** (`WireGuard/Noise` + `Magicsock` UDP hole punching + `DERP` relay) and the 1-click room simplicity of **Radmin VPN** — but with no Electron, no garbage collector (GC), **50–130× smaller** than mainstream alternatives, a native zero-UAC background service, universal LAN broadcast/multicast forwarding, and native **Windows, Linux, and macOS** support.

---

## Features (v0.3.0)

- **Native Background Service (Zero UAC / Zero `sudo` on Launch):** Run `bloodvpn service install` (or `Install-Service.bat` on Windows / `scripts/install-linux.sh` / `scripts/install-macos.sh`) once to install a native system service (`Windows Service`, Linux `systemd`, or macOS `launchd`). Afterwards, `Start-BloodVPN.bat` or `http://127.0.0.1:41642` opens instantly with **no UAC prompt and no console window**.
- **1-Click Room Experience (Radmin VPN Style):** Built-in local Web UI (`bloodvpn ui`), **Cloudflare Durable Objects TLS 1.3 WSS Relay** to punch through Double NAT & ISP CGNAT with zero port forwarding, automatic UPnP IGD port mapping, RFC 5389 STUN external IP discovery, and `BV1-...` room invite codes.
- **Tiny Native Binary (~1.15 MB):** Windows release archive is **~0.75 MB**, cold start takes **~90 ms**, live memory usage is **~5.6 MB RAM**, with zero GC pauses.
- **WireGuard-Style End-to-End Encryption (`Noise_IKpsk2`):** `X25519` + `BLAKE2s-256` + `PBKDF2-HMAC-SHA256` (100,000 iterations) + `HKDF-SHA256` + `ChaCha20-Poly1305` AEAD + 2048-bit RFC 6479 sliding anti-replay window + 12-byte TAI64N handshake anti-replay + automatic 120s rekeying / 180s expiry + explicit key zeroization. Even relay servers cannot decrypt your traffic.
- **Built-in Host Protection & Zero-Trust Hardening:** Default-deny **Gaming Mode** L3/L4 stateful TUN firewall + Cryptokey Routing (blocks SMB/445, RPC/135, NetBIOS/137-139, RDP/3389, WinRM/5985-5986, IP spoofing, IPv6, and fragments), pinned SHA-256 + Authenticode verification of `wintun.dll`, `%ProgramFiles%\BloodVPN` service staging, strict WebUI `Host`/`Origin`/`X-BloodVPN-Token`/CSP protection, and MAC-authenticated Disco hole punching.
- **Cross-Platform Native TUN (`10.66.0.0/16`):**
  - **Windows:** Official signed WireGuard `wintun.dll` driver + Win32 `iphlpapi` IPv4 configuration.
  - **Linux:** Native `/dev/net/tun` (`IFF_TUN | IFF_NO_PI`) + `ioctl` configuration + runtime `dlopen(libssl)` TLS 1.3 WebSocket client (zero static OpenSSL bloat).
  - **macOS:** Native kernel `utun` (`PF_SYSTEM`) + 4-byte `AF_INET` framing + `launchd` daemon.
- **Universal LAN Broadcast & Multicast Forwarding (All LAN Games):**
  - **Minecraft Java Auto-Bridge (`224.0.2.60:4445`):** Click *Open to LAN* in singleplayer and your world appears automatically in your friends' *Multiplayer → Scanning for games on your local network* list.
  - **Universal Encrypted `INNER_LAN_BCAST` Forwarding:** Automatically bridges UDP broadcasts (`255.255.255.255`, `10.66.255.255`) and game multicasts for **Minecraft Bedrock (`19132`), Warcraft III (`6112`), Terraria (`7777`), Counter-Strike / Source / L4D2 (`27015`), Factorio (`34197`)**, and other LAN games — with automatic OS noise filtering (SSDP, mDNS, NetBIOS, LLMNR, DHCP) and broadcast-storm protection (`LanFloodGuard`).
- **Smart NAT Traversal (Magicsock + Encrypted Relay):** Simultaneous direct UDP hole punching (`DiscoPing`/`DiscoPong`) across public and local LAN endpoints with live RTT measurement, seamlessly falling back to encrypted relay when strict symmetric NAT blocks direct UDP.
- **Three Hosting Modes:**
  - **Cloud Relay (`cloud`)** — bring-your-own Cloudflare Durable Objects relay (`relay-worker/`), works behind any NAT/CGNAT. Configure your deployed worker host via the WebUI **Cloud Relay** field, `BLOODVPN_CLOUD_HOST`, `--cloud-host`, or `cloud_host` in `bloodvpn.json`.
  - **Direct Host (`bloodvpn host`)** — all-in-one embedded coordinator/relay + client on the host PC.
  - **Self-Hosted VPS (`bloodvpn server`)** — standalone ultra-light coordinator/relay on your own server.

---

## Footprint Comparison

| VPN / Virtual LAN | Windows Archive / Installer | Disk Footprint (Win) | Live RAM | Free Limit | Minecraft / LAN Auto-Discovery |
| :--- | :---: | :---: | :---: | :--- | :--- |
| **BloodVPN v0.3.0** | **0.75 MB** (ZIP) | **1.56 MB** | **~5.6 MB** | Unlimited (`10.66.0.0/16`) | Built-in MC LAN + Universal Broadcast |
| **Radmin VPN** | ~50 MB | ~80 MB | ~35 MB | 150 users / network | Full L2 broadcast (Windows only) |
| **EasyTier** | ~32 MB | ~45 MB | ~40 MB | Unlimited (Open-Source) | Multicast / LAN mode |
| **ZeroTier** | ~15 MB | ~22 MB | ~20 MB | 10 devices | Full L2 Ethernet |
| **Tailscale** | ~70 MB | ~200 MB | ~55 MB | Unlimited (6 users) | L3 only (direct IP, no LAN broadcast) |
| **Hamachi** | ~13 MB | ~40 MB | ~28 MB | 5 devices | L2 broadcast |
| **NordVPN Meshnet** | ~125 MB | ~320 MB | ~250 MB | 60 devices | L3 only |

---

## Quick Start

### Option 1: 1-Click Background Service (Recommended — Zero UAC / Zero `sudo`)

#### Windows
1. Make sure `wintun.dll` (amd64) is next to `bloodvpn.exe` (or run `powershell -ExecutionPolicy Bypass -File .\scripts\fetch-wintun.ps1`).
2. Run **`Install-Service.bat`** **once** (accept UAC once to install the `BloodVPN` Windows Service and firewall rules).
3. From then on, run **`Start-BloodVPN.bat`** or open **`http://127.0.0.1:41642`** directly — **no UAC prompt and no console window**.
4. Configure your relay server (either deploy your own `relay-worker` below and enter its hostname in **Settings → Cloud Relay** / `BLOODVPN_CLOUD_HOST`, or use a self-hosted `IP:41641` coordinator).
5. Enter the same **Room** and **Password** as your friends and click **Connect**.
6. To remove the service later, run **`Uninstall-Service.bat`**.

#### Linux (`systemd`)
```bash
chmod +x scripts/install-linux.sh
./scripts/install-linux.sh
# Open http://127.0.0.1:41642 in your browser (no sudo needed afterwards)
```

#### macOS (`launchd`)
```bash
chmod +x scripts/install-macos.sh
./scripts/install-macos.sh
# Open http://127.0.0.1:41642 in your browser (no sudo needed afterwards)
```

You can also manage the background service directly via CLI on all platforms:
```bash
bloodvpn service install --ui-port 41642
bloodvpn service status
bloodvpn service stop
bloodvpn service start
bloodvpn service uninstall
```

---

### Option 2: Portable Mode (No Service Installation)

On Windows, simply double-click **`Start-BloodVPN.bat`** (requests Administrator rights for the Wintun adapter) or run:
```powershell
.\bloodvpn.exe ui --ui-port 41642
```

---

### Deploying Your Own Cloudflare Relay (`relay-worker`)

No third-party or personal relay endpoint is hardcoded in this build (`DEFAULT_CLOUD_HOST` is empty by default). To use `cloud` mode behind Double NAT / CGNAT, deploy the included Cloudflare Worker + Durable Object to your own Cloudflare account:

```bash
cd relay-worker
npx wrangler deploy
```

Wrangler prints your worker hostname (for example, `bloodvpn-relay.<your-subdomain>.workers.dev`). Pass it to BloodVPN in any of four ways:

1. **Web UI:** Open **Settings → Cloud Relay** and enter `<your-worker-host>`.
2. **Environment variable:**
   ```powershell
   $env:BLOODVPN_CLOUD_HOST = "<your-worker-host>"
   ```
3. **CLI flag:**
   ```powershell
   .\bloodvpn.exe join --server cloud --cloud-host <your-worker-host> --room mycraft --name Steve
   ```
4. **Config file (`bloodvpn.json`):** Set `"cloud_host": "<your-worker-host>"`.

---

### Option 3: CLI Modes (Self-Hosted VPS, Direct Host, or Config File)

#### Scenario A: Self-Hosted VPS (Works behind any NAT)
1. **On your VPS**, open UDP port `41641` and start the coordinator/relay:
   ```bash
   ./bloodvpn server --listen 0.0.0.0:41641
   ```
2. **On each player's machine (as Administrator / `sudo`):**
   ```powershell
   $env:BLOODVPN_PASSWORD = "<YOUR_ROOM_SECRET>"
   .\bloodvpn.exe join --server <YOUR_VPS_IP>:41641 --room mycraft --name Steve
   ```
   Friends join the same room with their own `--name` (or `--pass-stdin` / `--pass-file`):
   ```powershell
   $env:BLOODVPN_PASSWORD = "<YOUR_ROOM_SECRET>"
   .\bloodvpn.exe join --server <YOUR_VPS_IP>:41641 --room mycraft --name Alex
   ```
3. Players receive virtual IPs (`10.66.0.2`, `10.66.0.3`, ...).
4. **Play together:**
   - Click **Open to LAN** in Minecraft — the world appears automatically in friends' **Multiplayer** list with `[BloodVPN:Steve]`.
   - Or connect directly via virtual IP (e.g., `10.66.0.2:25565`).

#### Scenario B: Direct Host (No Separate VPS)
If the host has a public IP or forwarded UDP port `41641`:
```powershell
# Host (gets 10.66.0.2 and runs embedded coordinator/relay on :41641)
$env:BLOODVPN_PASSWORD = "<YOUR_ROOM_SECRET>"
.\bloodvpn.exe host --room mycraft --name Steve --port 41641

# Friends
$env:BLOODVPN_PASSWORD = "<YOUR_ROOM_SECRET>"
.\bloodvpn.exe join --server <HOST_IP>:41641 --room mycraft --name Alex
```

#### Scenario C: Persistent Config (`bloodvpn up`)
Generate an owner-only config with a persistent X25519 identity keypair and auto-generated random room secret:
```powershell
.\bloodvpn.exe init --config bloodvpn.json --name Steve --room mycraft --server 203.0.113.10:41641
.\bloodvpn.exe up --config bloodvpn.json
```

---

## Live Self-Test (No Admin / `sudo` Required)

Verify real OS UDP sockets, Noise_IKpsk2 cryptography, P2P hole punching, and Minecraft LAN discovery locally without root/admin privileges:
```powershell
.\bloodvpn.exe self-test
```
You can also run any client in userspace-only test mode with `--no-tun`.

---

## Building & Testing from Source

Requires the **[Blood](https://github.com/anomalyco/blood) v0.0.26** compiler and **LLVM/Clang** (`clang`, `lld`). On Windows, Visual Studio Build Tools + Windows SDK are also required.

```bash
# Type, ownership, and linear-resource verification
blood check

# Run full unit, end-to-end mesh, and negative security regression test suite (39 tests)
blood test

# Build optimized native executable
blood build bloodvpn.main -o ./bloodvpn      # Linux / macOS
blood build bloodvpn.main -o .\bloodvpn.exe  # Windows
```

---

## Project Architecture

| File | Responsibility |
| :--- | :--- |
| `src/crypto.blood` | `Noise_IKpsk2` handshake (`X25519`, `BLAKE2s`, `HKDF-SHA256`), `ChaCha20-Poly1305` AEAD, 64-bit anti-replay window |
| `src/wire.blood` | Compact binary UDP wire protocol (`BV1\0`: Handshake, Data, DiscoPing/Pong, Coord, Relay, `INNER_LAN_BCAST`) |
| `src/ipv4.blood` | Fast IPv4/UDP parser, RFC 1071 checksums, LAN broadcast OS-noise filter, synthetic packet builder |
| `src/server.blood` | Room coordinator (`10.66.0.x`), STUN public endpoint reflector, and encrypted DERP relay |
| `src/magicsock.blood` | Tailscale-inspired routing engine: direct P2P hole punching, live RTT, automatic relay failover |
| `src/mc_lan.blood` | Minecraft Java LAN multicast (`224.0.2.60:4445`) sniffer and TUN injector with echo-loop protection |
| `src/lan_bridge.blood` | Universal LAN Broadcast/Multicast bridge (Bedrock, WC3, Terraria, Source/CS, Factorio) + storm guard |
| `src/service.blood` + `c/win_service.c` + `c/service_posix.c` | Native background service layer: Windows Service (SCM), Linux `systemd`, macOS `launchd` |
| `src/tun.blood` + `c/wintun_bridge.c` + `c/tun_posix.c` | Native TUN drivers: Windows Wintun, Linux `/dev/net/tun`, macOS `utun` |
| `src/cloud.blood` + `c/cloud_relay.c` + `c/cloud_relay_posix.c` | TLS 1.3 WSS client for Cloudflare Durable Objects (WinHTTP on Windows, `dlopen(libssl)` on POSIX) |
| `relay-worker/src/index.js` | Cloudflare Workers + Durable Objects room coordinator and encrypted binary WebSocket relay |
| `src/node.blood` | Zero-GC node event loop (UDP + TUN + LAN Bridge + optional embedded server + graceful shutdown) |
| `src/nat.blood` | RFC 5389 STUN client, UPnP IGD router port forwarding, and `BV1-...` invite code codec |
| `src/webui.blood` | Embedded local HTTP dashboard (`http://127.0.0.1:41642`) written in pure Blood |
| `src/main.blood` | CLI (`ui`, `service`, `server`, `host`, `join`, `up`, `init`, `keygen`, `self-test`, `version`) |

---

> **Security Note:** The Blood language is currently `pre-alpha` (`0.0.26`), and its standard cryptography library (`std.crypto`) has not undergone an independent third-party security audit. BloodVPN is great for playing Minecraft and LAN games with friends, but should not be relied upon for high-stakes enterprise or financial security.
