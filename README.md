# Ubuntu CyberGhost Menu

Small interactive Bash menu to connect and disconnect the CyberGhost VPN CLI on Ubuntu and to inspect the current tunnel status.

## Prerequisites

The script checks for these commands at startup and exits with a list of anything missing:

| Command | Purpose | Ubuntu package |
| --- | --- | --- |
| `cyberghostvpn` | VPN client CLI | CyberGhost Linux app (official installer) |
| `openvpn` | Report the active remote server | `openvpn` |
| `jq` | Parse the public IP response | `jq` |
| `curl` | Query public IP | `curl` |
| `ip` | Show the `tun0` interface | `iproute2` |

Install the system packages:

```bash
sudo apt update
sudo apt install -y openvpn jq curl iproute2
```

Install `cyberghostvpn` from the official CyberGhost Linux download and confirm it is on your `PATH`:

```bash
cyberghostvpn --version
```

The menu runs connect and disconnect through `sudo`, so your user needs permission to run `sudo`.

## Usage

```bash
chmod +x cyberghost-menu.sh
./cyberghost-menu.sh
```

Menu options:

1. Connect to a server. Prompts for an ISO 3166-1 alpha-2 country code (two letters, upper or lower case; `ES` is used when the prompt is left empty).
2. Disconnect and stop the tunnel.
3. Show detailed status: OpenVPN remote server, `tun0` address and public IP.
4. Exit.

## Notes

- The country code is entered at connect time. It is normalized to upper case and validated as two letters before calling `cyberghostvpn`; a country without CyberGhost servers is reported by the CLI itself.
- `cyberghostvpn --status` returns a non-zero exit code when the VPN is disconnected; the menu tolerates that instead of exiting.
- Detecting the remote server depends on the `openvpn` process command line. If CyberGhost changes how it launches the tunnel, option 3 may need updating.

## License

MIT, see [LICENSE](LICENSE).
