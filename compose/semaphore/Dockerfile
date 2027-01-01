# Adds the tools scripts/run-ansible.sh needs (an ephemeral OpenBao-signed SSH
# cert, ansible-playbook is invoked from the checked-out Ansible repo itself)
# on top of the upstream Semaphore image. SEMAPHORE_VERSION is a build arg
# fed from compose/.env.example by docker-compose.yml (build.args), so the
# version is tracked in exactly one place (the renovate-managed pin), not
# duplicated here as a second literal that can drift from it. No default: a
# bare `docker build` without --build-arg fails instead of silently
# resolving to a stale image.
ARG SEMAPHORE_VERSION
FROM semaphoreui/semaphore:${SEMAPHORE_VERSION}

# The OpenBao CLI scripts/run-ansible.sh uses to log in and mint the SSH cert.
# Fleet servers run OpenBao 2.7.1; the runner pins the official 2.7.2 CLI
# release archive and verifies it against the release's checksums file.
# renovate: datasource=github-releases depName=openbao/openbao extractVersion=^v(?<version>.*)$
ARG BAO_VERSION=2.7.4

# uv runs the pinned benchmark converter during campaign preflight. Install the
# official musl release in the image so the execution plane owns the binary.
# renovate: datasource=github-releases depName=astral-sh/uv
ARG UV_VERSION=0.14.0

# The Hugging Face CLI (`hf`) the model-trial preflight runs on the controller:
# Hub metadata, the revision-pinned file tree, and downloads.
# renovate: datasource=pypi depName=huggingface_hub
ARG HF_HUB_VERSION=2.8.0

USER root
# Every tool and library below is reached by a role that runs ON THE
# CONTROLLER, so a missing one fails the play rather than the target. Each
# was found the same way: an outage whose message named something else.
#   openssl     generating credential material in the secrets-seeding roles
#   bind-tools  the resolution fallbacks (dig) in routing and object storage
#   netaddr     address filters in the identity and inventory roles
#   proxmoxer   the guest start/verify modules
#   hvac        secret-store access
#   paramiko    the container connection transport
#   pynautobot  Nautobot API access in the collection sync roles
#   netutils    network value transforms in the collection sync-in role
#   aiohttp     asynchronous API requests in the Nautobot collection
#   opentelemetry-{api,sdk,exporter-otlp}
#               the community.general.opentelemetry callback plugin's run
#               tracing (ansible-proxmox-ai ansible.cfg)
# Verified present in the base image and therefore NOT repeated here:
# boto3/botocore, jmespath, cryptography, passlib, gpg/gpgv.
RUN apk add --no-cache curl jq yq-go openssh-client git bash nodejs npm py3-pip py3-requests aws-cli openssl bind-tools \
    && for venv in /opt/semaphore/apps/ansible/*/venv; do [ -d "$venv" ] && "$venv/bin/pip" install --no-cache-dir hvac paramiko netaddr proxmoxer pynautobot netutils aiohttp opentelemetry-api opentelemetry-sdk opentelemetry-exporter-otlp || true; done \
    && mkdir -p /usr/lib/python3.12/site-packages \
    && echo "/opt/semaphore/apps/ansible/13.5.0/venv/lib/python3.12/site-packages" > /usr/lib/python3.12/site-packages/venv.pth

RUN set -eu \
    && case "$(apk --print-arch)" in \
         aarch64) BAO_ARCH=arm64 ;; \
         x86_64)  BAO_ARCH=amd64 ;; \
         *) echo "unsupported arch: $(apk --print-arch)" >&2; exit 1 ;; \
       esac \
    && cd /tmp \
    && curl -fsSLO "https://github.com/openbao/openbao/releases/download/v${BAO_VERSION}/openbao_${BAO_VERSION}_linux_${BAO_ARCH}.tar.gz" \
    && curl -fsSLO "https://github.com/openbao/openbao/releases/download/v${BAO_VERSION}/checksums.txt" \
    && grep " openbao_${BAO_VERSION}_linux_${BAO_ARCH}.tar.gz$" checksums.txt | sha256sum -c - \
    && tar -xzf "openbao_${BAO_VERSION}_linux_${BAO_ARCH}.tar.gz" bao \
    && install -m 0755 bao /usr/local/bin/bao \
    && rm -f "openbao_${BAO_VERSION}_linux_${BAO_ARCH}.tar.gz" checksums.txt bao \
    && bao version

RUN set -eu \
    && case "$(apk --print-arch)" in \
         aarch64) UV_ARCH=aarch64 ;; \
         x86_64)  UV_ARCH=x86_64 ;; \
         *) echo "unsupported arch: $(apk --print-arch)" >&2; exit 1 ;; \
       esac \
    && cd /tmp \
    && UV_ARCHIVE="uv-${UV_ARCH}-unknown-linux-musl.tar.gz" \
    && curl -fsSLO "https://releases.astral.sh/github/uv/releases/download/${UV_VERSION}/${UV_ARCHIVE}" \
    && curl -fsSLO "https://releases.astral.sh/github/uv/releases/download/${UV_VERSION}/${UV_ARCHIVE}.sha256" \
    && sha256sum -c "${UV_ARCHIVE}.sha256" \
    && tar -xzf "${UV_ARCHIVE}" \
    && install -m 0755 "uv-${UV_ARCH}-unknown-linux-musl/uv" /usr/local/bin/uv \
    && install -m 0755 "uv-${UV_ARCH}-unknown-linux-musl/uvx" /usr/local/bin/uvx \
    && rm -rf "${UV_ARCHIVE}" "${UV_ARCHIVE}.sha256" "uv-${UV_ARCH}-unknown-linux-musl" \
    && uv --version

# Installed as a uv tool in its own environment on the system Python, with the
# entry point on PATH for every user.
RUN UV_TOOL_DIR=/opt/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin \
      uv tool install --no-cache --python /usr/bin/python3 "huggingface_hub==${HF_HUB_VERSION}" \
    && hf version

# The PLAY RECAP assertion wrapper every Ansible template invokes instead of
# calling run-ansible.sh directly — see the script for why.
COPY scripts/semaphore-run-ansible.sh /usr/local/bin/semaphore-run-ansible.sh
# The KV-to-environment exporter the wrapper re-execs through to load the run
# environment before the playbook starts.
COPY scripts/openbao-exec-env.sh /usr/local/bin/openbao-exec-env.sh
# The git credential helper. Installed WITHOUT the .sh suffix because git
# resolves `credential.helper openbao` to `git-credential-openbao` on PATH.
COPY scripts/git-credential-openbao.sh /usr/local/bin/git-credential-openbao
# Shared AppRole CLI pinned to homelab-contracts v5.38.0.
ADD --checksum=sha256:0cc36e4c745ad9163e39aca521789a0733070059a69670c790e8b9e867c14c8e --chmod=0755 https://raw.githubusercontent.com/jpe-ansible/homelab-contracts/2be2e713ed203f1fd02304a157b706d4d0b1cbed/ansible/roles/bao_approle_cli/files/bao-approle /usr/local/bin/bao-approle
RUN chmod +x /usr/local/bin/semaphore-run-ansible.sh /usr/local/bin/openbao-exec-env.sh \
      /usr/local/bin/git-credential-openbao

# Every github.com clone — repositories and their submodules alike — gets an
# ephemeral installation token minted per request instead of a stored
# credential. System scope so it applies to every git process in the
# container, whichever user runs it; scoped to github.com so no other host
# consults it. The username is the App-token convention; the helper emits it
# too, so a partial read still authenticates.
RUN git config --system credential.https://github.com.helper openbao \
    && git config --system credential.https://github.com.useHttpPath true \
    && git config --system credential.https://github.com.username x-access-token

# Git 2.47+ runs `git maintenance run --auto` detached after a fetch. It
# writes commit-graph files into a checkout while Semaphore deletes and
# re-clones that checkout, so the delete fails with "directory not empty".
# Maintenance stays off: every task works from a throwaway clone.
RUN git config --system maintenance.auto false \
    && git config --system maintenance.autoDetach false \
    && git config --system gc.auto 0

# hermes_agent's content-bundle build runs on THIS controller, never on a
# target guest (roles/hermes_agent/tasks/assert_curriculum_and_policy.yml
# asserts `nix --version` before any config deploys, delegate_to: localhost).
# Without this, that assert fails on every hermes_agent/hermes_ui_docker
# converge. Alpine's own community repo ships nix natively for musl (no
# glibc-only installer needed) — install it in single-user mode: no daemon,
# no nixbld build users, /nix owned by the unprivileged runtime user. Both
# /nix/store and /nix/var/nix exist and are writable by that user: without
# /nix/var/nix, nix falls back to a chroot store.
# min-free and max-free make nix collect unused store paths by itself when a
# build finds less than 25 GiB free on the disk the containers share.
RUN apk add --no-cache nix \
    && mkdir -p /etc/nix \
    && printf 'sandbox = false\nexperimental-features = nix-command flakes\nmin-free = 25G\nmax-free = 35G\n' > /etc/nix/nix.conf \
    && mkdir -p /nix/store /nix/var/nix \
    && chown -R semaphore:root /nix /etc/nix

# Drop back to the image's own unprivileged user for runtime.
USER semaphore

# Build-time proof that nix opens the real store and can build there: the
# store URL is plain `local` (a missing /nix/var/nix gives a chroot store),
# and a one-line local derivation builds. nix store info writes its report to
# stderr, so both streams are captured, and the report prints on every path.
RUN rc=0; nix store info > /tmp/nix-store-info 2>&1 || rc=$?; \
    cat /tmp/nix-store-info \
    && [ "$rc" -eq 0 ] \
    && grep -qx 'Store URL: local' /tmp/nix-store-info \
    && rm /tmp/nix-store-info \
    && nix build --no-link --impure --expr 'derivation { name = "store-guard"; system = builtins.currentSystem; builder = "/bin/sh"; args = [ "-c" "echo ok > $out" ]; }'
