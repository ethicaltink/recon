# Recon toolbox built on top of your sysadmin base
FROM tmtinktink/sysadmin:latest

LABEL org.opencontainers.image.title="recon"
LABEL org.opencontainers.image.description="Recon toolbox: nmap, masscan, amass, subfinder, httpx, ffuf, naabu, nuclei, gobuster, feroxbuster"
LABEL org.opencontainers.image.authors="tmtinktink"
LABEL org.opencountainers.image.licenses="MIT"

## Root for install steps
USER root

# Use bash for subsequent RUN commands
SHELL ["/bin/bash", "-c"]

## 1) Apt installs
RUN set -euxo pipefail; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      bash \
      nmap \
      masscan \
      dirb \
      unzip \
      p7zip-full \
      xz-utils \
      ca-certificates \
      curl \
      tar \
      gzip; \
    rm -rf /var/lib/apt/lists/*

## 2) Install verify_asset helper script to /usr/local/bin (usable across RUN layers)
RUN set -euxo pipefail; \
  cat >/usr/local/bin/verify_asset <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
file="${1:-}"
remote_sha_url="${2:-}"   # intentionally unused; pass "-" from caller
pinned_sha="${3:-}"
tmpdir="${4:-/tmp}"

if [[ -z "$file" || -z "$tmpdir" ]]; then
  echo "usage: verify_asset <file> <remote_sha_url|-> <pinned_sha|-> <tmpdir>" >&2
  exit 2
fi

if [[ -z "${pinned_sha:-}" || "${pinned_sha}" == "-" ]]; then
  echo "No pinned SHA provided for ${file} — aborting." >&2
  exit 1
fi

echo "${pinned_sha}  $(basename "$file")" > "${tmpdir}/check2.sha"
( cd "$tmpdir" && sha256sum -c check2.sha )
EOF
RUN chmod +x /usr/local/bin/verify_asset

## 3) Versions + per-arch URLs + per-arch SHAs
##    NOTE: Any "ENTER URL HERE" / "PASTE_*" placeholders will be skipped during build.
ENV \
    AMASS_VER="v5.0.1" \
    AMASS_URL_AMD64="https://github.com/owasp-amass/amass/releases/download/v5.0.1/amass_linux_amd64.tar.gz" \
    AMASS_SHA_AMD64="ca0682b7f504c7016e8991505aa1bf343b1bf02e64946ce8575891bda037b8e6" \
    AMASS_URL_ARM64="https://github.com/owasp-amass/amass/releases/download/v5.0.1/amass_linux_arm64.tar.gz" \
    AMASS_SHA_ARM64="286403bcb0e8dcf8e989f76584a848b179007872ed5258234f77810babf6b771" \
\
    SUBFINDER_VER="v2.9.0" \
    SUBFINDER_URL_AMD64="https://github.com/projectdiscovery/subfinder/releases/download/v2.9.0/subfinder_2.9.0_linux_amd64.zip" \
    SUBFINDER_SHA_AMD64="7588d91a483613b74f00679b571f445760eb79f3760e814c02925d01e4ffe570" \
    SUBFINDER_URL_ARM64="https://github.com/projectdiscovery/subfinder/releases/download/v2.9.0/subfinder_2.9.0_linux_arm64.zip" \
    SUBFINDER_SHA_ARM64="46365789eb3ebecd301a8075203caa2f3da59081ba1a2d5b9ea089cf8e39a51b" \
\
    HTTPX_VER="v1.7.1" \
    HTTPX_URL_AMD64="https://github.com/projectdiscovery/httpx/releases/download/v1.7.1/httpx_1.7.1_linux_amd64.zip" \
    HTTPX_SHA_AMD64="865806a4eec321368e365b419baa3abdc0deb0d4ba598fe85a548a7c8682eb30" \
    HTTPX_URL_ARM64="https://github.com/projectdiscovery/httpx/releases/download/v1.7.1/httpx_1.7.1_linux_arm64.zip" \
    HTTPX_SHA_ARM64="54cec49934ff60bc78980d3f6f4bff01742ca50214183d78b2c336f40db2dda3" \
\
    FFUF_VER="v2.1.0" \
    FFUF_URL_AMD64="https://github.com/ffuf/ffuf/releases/download/v2.1.0/ffuf_2.1.0_linux_amd64.tar.gz" \
    FFUF_SHA_AMD64="fc2c82736c14dcbea4daf3d3cf3878c1c4773008ba45c2bc0fceba7d17b40bb5" \
    FFUF_URL_ARM64="https://github.com/ffuf/ffuf/releases/download/v2.1.0/ffuf_2.1.0_linux_arm64.tar.gz" \
    FFUF_SHA_ARM64="PASTE_ARM64_HASH_HERE" \
\
    NAABU_VER="v2.3.5" \
    NAABU_URL_AMD64="https://github.com/projectdiscovery/naabu/releases/download/v2.3.5/naabu_2.3.5_linux_amd64.zip" \
    NAABU_SHA_AMD64="b9bdd64883b3f8e3962794889f234ec84e4a563b348ba757a715ee44500e39b5" \
    NAABU_URL_ARM64="ENTER URL HERE" \
    NAABU_SHA_ARM64="PASTE_ARM64_HASH_HERE" \
\
    NUCLEI_VER="v3.4.10" \
    NUCLEI_URL_AMD64="https://github.com/projectdiscovery/nuclei/releases/download/v3.4.10/nuclei_3.4.10_linux_amd64.zip" \
    NUCLEI_SHA_AMD64="234c12cc5288af071abdcd6f854245b6067345556e1235cf96b76725c1004357" \
    NUCLEI_URL_ARM64="https://github.com/projectdiscovery/nuclei/releases/download/v3.4.10/nuclei_3.4.10_linux_arm64.zip" \
    NUCLEI_SHA_ARM64="d1ed1a5c0df49d8fcd64cab4ff5840b793d6bf133b082bb6a7f67d5fc0f9c327" \
\
    GOBUSTER_VER="v3.1.0" \
    GOBUSTER_URL_AMD64="https://github.com/OJ/gobuster/releases/download/v3.1.0/gobuster-linux-amd64.7z" \
    GOBUSTER_SHA_AMD64="7f11cba97772ac4f276177d5d782e6ebda58fbdbbbf959d6cb02e0454bc52e14" \
    GOBUSTER_URL_ARM64="ENTER URL HERE (.tar.gz preferred)" \
    GOBUSTER_SHA_ARM64="PASTE_ARM64_HASH_HERE" \
\
    FEROX_VER="v2.13.0" \
    FEROX_URL_AMD64="https://github.com/epi052/feroxbuster/releases/download/v2.13.0/x86_64-linux-feroxbuster.tar.gz" \
    FEROX_SHA_AMD64="94a2968db689350094f02a8d2b40d127c33c52c72caff007c043f75d65885634" \
    FEROX_URL_ARM64="ENTER URL HERE (.tar.gz or .tar.xz or .7z)" \
    FEROX_SHA_ARM64="PASTE_ARM64_HASH_HERE"

## 4) Download, verify (pinned SHA), and extract any of: .zip, .tar.gz, .tar.xz, .7z
RUN set -euxo pipefail; \
    ARCH="$(dpkg --print-architecture)"; \
    case "$ARCH" in \
      amd64) \
        AMASS_URL="$AMASS_URL_AMD64"; AMASS_SHA="$AMASS_SHA_AMD64"; \
        SUBFINDER_URL="$SUBFINDER_URL_AMD64"; SUBFINDER_SHA="$SUBFINDER_SHA_AMD64"; \
        HTTPX_URL="$HTTPX_URL_AMD64"; HTTPX_SHA="$HTTPX_SHA_AMD64"; \
        FFUF_URL="$FFUF_URL_AMD64"; FFUF_SHA="$FFUF_SHA_AMD64"; \
        NAABU_URL="$NAABU_URL_AMD64"; NAABU_SHA="$NAABU_SHA_AMD64"; \
        NUCLEI_URL="$NUCLEI_URL_AMD64"; NUCLEI_SHA="$NUCLEI_SHA_AMD64"; \
        GOBUSTER_URL="$GOBUSTER_URL_AMD64"; GOBUSTER_SHA="$GOBUSTER_SHA_AMD64"; \
        FEROX_URL="$FEROX_URL_AMD64"; FEROX_SHA="$FEROX_SHA_AMD64"; \
      ;; \
      arm64) \
        AMASS_URL="$AMASS_URL_ARM64"; AMASS_SHA="$AMASS_SHA_ARM64"; \
        SUBFINDER_URL="$SUBFINDER_URL_ARM64"; SUBFINDER_SHA="$SUBFINDER_SHA_ARM64"; \
        HTTPX_URL="$HTTPX_URL_ARM64"; HTTPX_SHA="$HTTPX_SHA_ARM64"; \
        FFUF_URL="$FFUF_URL_ARM64"; FFUF_SHA="$FFUF_SHA_ARM64"; \
        NAABU_URL="$NAABU_URL_ARM64"; NAABU_SHA="$NAABU_SHA_ARM64"; \
        NUCLEI_URL="$NUCLEI_URL_ARM64"; NUCLEI_SHA="$NUCLEI_SHA_ARM64"; \
        GOBUSTER_URL="$GOBUSTER_URL_ARM64"; GOBUSTER_SHA="$GOBUSTER_SHA_ARM64"; \
        FEROX_URL="$FEROX_URL_ARM64"; FEROX_SHA="$FEROX_SHA_ARM64"; \
      ;; \
      *) echo "Unsupported architecture: $ARCH" && exit 1 ;; \
    esac; \
    TMPDIR="$(mktemp -d)"; \
    echo "tmpdir=$TMPDIR arch=$ARCH"; \
    \
    extract() { \
      # $1: archive path  $2: dest dir 
      set -euo pipefail; \
      f="$1"; d="$2"; mkdir -p "$d"; \
      case "$f" in \
        *.zip) unzip -q "$f" -d "$d" ;; \
        *.tar.gz|*.tgz) tar -xzf "$f" -C "$d" ;; \
        *.tar.xz) tar -xJf "$f" -C "$d" ;; \
        *.7z) 7z x -y -o"$d" "$f" >/dev/null ;; \
        *) echo "Unknown archive format: $f" >&2; exit 1 ;; \
      esac; \
    }; \
    \
    should_skip() { \
      # returns 0 (true) if url/sha look like placeholders
      local url="$1" sha="$2"; \
      [[ -z "$url" || -z "$sha" || "$url" == *"ENTER URL HERE"* || "$sha" == PASTE_* || "$sha" == "-" ]]; \
    }; \
    \
    install_tool() { \
      # $1: NAME   $2: URL   $3: SHA   $4: EXPECTED_BIN_NAME
      set -euo pipefail; \
      local name="$1" url="$2" sha="$3" bin="$4"; \
      if should_skip "$url" "$sha"; then \
        echo "Skipping ${name}: missing/placeholder URL or SHA"; \
        return 0; \
      fi; \
      # keep archive's original filename so extract() can detect format
      local fn; fn="$(basename "$url")"; \
      local f="${TMPDIR}/${fn}"; local d="${TMPDIR}/${name}_x"; \
      echo "Downloading ${name} from ${url}"; \
      curl -fsSL -o "$f" "$url"; \
      verify_asset "$f" "-" "$sha" "$TMPDIR"; \
      extract "$f" "$d"; \
      # try common locations for the binary
      local found=""; \
      for p in "$d/$bin" "$d"/*/"$bin" "$d"/*/*/"$bin"; do \
        if [[ -f "$p" ]]; then found="$p"; break; fi; \
      done; \
      if [[ -z "$found" ]]; then \
        found="$(find "$d" -type f -name "$bin" | head -n1 || true)"; \
      fi; \
      [[ -n "$found" ]] || { echo "Could not find binary '$bin' in ${name} archive"; exit 1; }; \
      mv "$found" "/usr/local/bin/${bin}"; chmod +x "/usr/local/bin/${bin}"; \
      echo "Installed ${bin} -> /usr/local/bin/${bin}"; \
    }; \
    \
    install_tool amass       "$AMASS_URL"      "$AMASS_SHA"      amass; \
    install_tool subfinder   "$SUBFINDER_URL"  "$SUBFINDER_SHA"  subfinder; \
    install_tool httpx       "$HTTPX_URL"      "$HTTPX_SHA"      httpx; \
    install_tool ffuf        "$FFUF_URL"       "$FFUF_SHA"       ffuf; \
    install_tool naabu       "$NAABU_URL"      "$NAABU_SHA"      naabu; \
    install_tool nuclei      "$NUCLEI_URL"     "$NUCLEI_SHA"     nuclei; \
    install_tool gobuster    "$GOBUSTER_URL"   "$GOBUSTER_SHA"   gobuster; \
    install_tool feroxbuster "$FEROX_URL"      "$FEROX_SHA"      feroxbuster; \
    \
    echo "Installed versions (missing ones were skipped):"; \
    amass -version || true; \
    subfinder -version || true; \
    httpx -version || true; \
    ffuf -v || true; \
    naabu -version || true; \
    nuclei -version || true; \
    gobuster -V || true; \
    feroxbuster --version || true; \
    rm -rf "$TMPDIR"

## 5) Create recon-specific mount points (owned by sysadmin)
RUN set -euxo pipefail; \
    mkdir -p /opt/wordlists /data/recon; \
    chown -R sysadmin:sysadmin /opt/wordlists /data/recon

VOLUME ["/opt/wordlists", "/data/recon"]

## 6) Drop privileges and default working dir
USER sysadmin
WORKDIR /home/sysadmin
CMD ["bash"]
