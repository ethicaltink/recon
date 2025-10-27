# 🔎 Recon Toolbox (built on tmtinktink/sysadmin)

A containerized reconnaissance toolkit based on the `tmtinktink/sysadmin` image.  
This image bundles common OSINT and network discovery tools (nmap, masscan, amass, subfinder, httpx, ffuf, naabu, nuclei, gobuster, feroxbuster, and others) into a portable container for safe, repeatable reconnaissance and testing workflows.

---

## ⚙️ Purpose

This image is intended to provide a convenient, consistent environment for:
- Network and host discovery
- Subdomain enumeration and service probing
- HTTP probing and content discovery
- Template-based scanning and vulnerability reconnaissance

Use it for authorized testing, lab exercises, training, and automation in controlled environments.

---

## ✨ Included Tools (high-level)

- Network discovery / scanning: `nmap`, `masscan`, `naabu`
- Subdomain / DNS discovery: `amass`, `subfinder`
- HTTP probing & fuzzing: `httpx`, `ffuf`, `feroxbuster`, `gobuster`
- Vulnerability / template scanning: `nuclei`
- Helpers / common utils: `curl`, `tar`, `gzip`, `unzip`, `7z` (via `p7zip-full`)

> Not all tools may be present on every architecture; some assets are downloaded and installed at build time and may be skipped if a URL or pinned SHA is not provided.

---

## 🚀 Quick Start

Run an interactive shell (bind mounts recommended for results/wordlists):

```bash
docker run -it --rm   -v "$(pwd):/data/recon"   -v /path/to/wordlists:/opt/wordlists   tmtinktink/recon
```

Start with a shell:

```bash
docker run -it tmtinktink/recon bash
```

Example: run a basic nmap scan inside the container:

```bash
nmap -sS -Pn -p- 198.51.100.10
```

---

## 📁 Volumes & Paths

| Path | Purpose |
|------|---------|
| `/opt/wordlists` | Optional wordlists (mounted by user) |
| `/data/recon` | Persistent scan output, reports, and artifacts |

These paths are created and owned by the non-root `sysadmin` user.

---

## 🔐 Security & Responsible Use

- **Authorized testing only.** Run these tools only against systems and networks you own or where you have explicit permission to test.
- **Container privileges.** The image performs privileged installs during build but runs as non-root (`sysadmin`) by default at runtime.
- **Supply-chain caution.** Several tools are downloaded at build time using pinned SHAs when available. Verify and pin checksums for any additional binaries you add.

---

## 🧩 Extending the Image

To add or pin tools, update the Dockerfile's environment variables or add install steps. The build uses helper logic to verify SHA-256 checksums of downloaded assets when a pinned SHA is supplied.

---

## 📝 License

This repository is intended for public use. If you publish this image or repository, include a LICENSE (e.g., MIT) to make reuse terms clear.

---

## ⚠️ Disclaimer

This image is provided "as-is". The maintainers are not responsible for misuse. Always follow applicable laws and organizational policies when performing reconnaissance or security testing.
