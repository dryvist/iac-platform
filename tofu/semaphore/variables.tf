variable "semaphore_api_base_url" {
  description = <<-EOT
    HTTPS base URL of the Semaphore API, including the /api suffix.

    Optional. Left null it is derived from the base domain the store already
    holds (see locals.tf), which is what lets a remote run work without the
    real domain being committed here OR set as a workspace variable. Pass it
    explicitly only to point a run at something other than the deployed API.
  EOT
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.semaphore_api_base_url == null || can(regex("^https://", var.semaphore_api_base_url))
    error_message = "semaphore_api_base_url must be an HTTPS URL."
  }

  # The API sits behind the same Traefik forward-auth as the UI unless the
  # ingress carries a bypass for the token-authenticated paths. Semaphore's API
  # returns 401 on its own for every path except /api/ping and the /api/auth
  # browser-login surface, so the bypass is narrowed to the former and this
  # provider authenticates with its bearer token as normal. Without that bypass
  # every call here is answered by a 302 to the auth portal, which the provider
  # reports as a confusing decode error rather than as an auth failure.
  validation {
    condition     = var.semaphore_api_base_url == null || can(regex("/api$", var.semaphore_api_base_url))
    error_message = "semaphore_api_base_url must end in /api — the provider appends resource paths to it, not the /api prefix."
  }
}

variable "project_name" {
  description = "Name prefix of the Semaphore projects; each is \"<prefix>-<project>\" (project.tf)."
  type        = string
  default     = "homelab"
}

variable "ansible_repositories" {
  description = <<-EOT
    Ansible repositories Semaphore may run, keyed by short name.

    `url` is the public clone URL. `branch` is the DEPLOYED ref — the one the
    unsuffixed template runs and the only one anything scheduled may touch. It
    may name a branch or a release tag. Each release-tag value has a Renovate
    annotation above it that proposes the next tag.
    `preview_branches` names further refs the same repository may be run from
    on demand; each gets its own repository entry, its own templates and its
    own tab in the UI, so which ref a run used is never inferred.

    Cloned over HTTPS (a private repository is read with the git credential
    helper of the image): nothing here needs a deploy key, which is why every
    repository and inventory references the `none`-type key.

    Only remote HTTPS origins are permitted, and the validations below enforce
    it. SemaphoreUI itself accepts `ssh`, `http`, `file` and `git` URIs and
    bare absolute paths; a path- or file-scheme repository would let a run
    execute whatever happens to be sitting on the plane's filesystem, which is
    unreviewed, unversioned and invisible to anyone reading this root. There is
    no case for it here.
  EOT

  type = map(object({
    url              = string
    branch           = string
    preview_branches = optional(list(string), [])
  }))

  default = {
    ansible-proxmox = {
      url              = "https://github.com/dryvist/ansible-proxmox.git"
      branch           = "v2"
      preview_branches = ["develop"]
    }
    ansible-proxmox-apps = {
      url              = "https://github.com/dryvist/ansible-proxmox-apps.git"
      branch           = "v5"
      preview_branches = ["develop"]
    }
    ansible-secrets-management = {
      url              = "https://github.com/jpe-ansible/ansible-secrets-management.git"
      branch           = "v0"
      preview_branches = ["develop"]
    }
    ansible-proxmox-ai = {
      url              = "https://github.com/dryvist/ansible-proxmox-ai.git"
      branch           = "v2"
      preview_branches = ["develop"]
    }
    # No develop branch upstream: this repository releases from main only, so
    # naming one here would produce a template whose every run fails to clone.
    ansible-splunk = {
      url    = "https://github.com/jpe-ansible/ansible-splunk.git"
      branch = "v0"
    }
    ansible-smarthome = {
      url    = "https://github.com/jpe-ansible/ansible-smarthome.git"
      branch = "v0"
    }
    ansible-business = {
      url    = "https://github.com/jpe-ansible/ansible-business.git"
      branch = "v0"
    }
    ansible-networking = {
      url    = "https://github.com/jpe-ansible/ansible-networking.git"
      branch = "v0"
    }
    ansible-observability = {
      url    = "https://github.com/jpe-ansible/ansible-observability.git"
      branch = "v0"
    }
    ansible-agents = {
      url    = "https://github.com/jpe-ansible/ansible-agents.git"
      branch = "v0"
    }
    ansible-cicd = {
      url    = "https://github.com/jpe-ansible/ansible-cicd.git"
      branch = "v0"
    }
    ansible-productivity = {
      url    = "https://github.com/jpe-ansible/ansible-productivity.git"
      branch = "v0"
    }
    ansible-automation = {
      url    = "https://github.com/jpe-ansible/ansible-automation.git"
      branch = "v0"
    }
    ansible-database = {
      url    = "https://github.com/jpe-ansible/ansible-database.git"
      branch = "v0"
    }
    ansible-hermes = {
      url    = "https://github.com/jpe-ansible/ansible-hermes.git"
      branch = "v0"
    }
    ansible-llm = {
      url    = "https://github.com/jpe-ansible/ansible-llm.git"
      branch = "v0"
    }
    ansible-storage = {
      url    = "https://github.com/jpe-ansible/ansible-storage.git"
      branch = "v0"
    }
    # Every run checks that its commit is the head of main.
    proxmox-nodes = {
      url    = "https://github.com/jpe-ansible/ansible-proxmox.git"
      branch = "main"
    }
  }

  validation {
    condition     = alltrue([for r in var.ansible_repositories : can(regex("^https://", r.url))])
    error_message = "Every repository url must be an HTTPS clone URL. Path-based and file:// repositories are never permitted: a run must only ever execute a reviewed, pushed commit."
  }

  validation {
    condition     = alltrue([for r in var.ansible_repositories : length(trimspace(r.branch)) > 0])
    error_message = "Every repository must name a branch; an empty branch is what SemaphoreUI treats as a path-based repository."
  }

  validation {
    condition = alltrue([
      for r in var.ansible_repositories : alltrue([
        for b in r.preview_branches : length(trimspace(b)) > 0 && b != r.branch
      ])
    ])
    error_message = "Every preview branch must be non-empty and different from the deployed branch; repeating the deployed branch would create two entries racing for the same name."
  }
}

variable "openbao_address" {
  description = <<-EOT
    Internal HTTPS address of the secret store. Published to runs as BAO_ADDR,
    and the single input every other endpoint in this root is derived from.

    Supplied as TF_VAR_openbao_address in the run environment. That value is
    already present there as the store address the dynamic-credential flow
    uses, so passing it here discloses nothing new — and it keeps the real
    domain out of this repository, which is the actual requirement.
  EOT
  type        = string

  validation {
    condition     = can(regex("^https://openbao\\.[a-z0-9.-]+$", var.openbao_address))
    error_message = "openbao_address must be https://openbao.<domain> with no path or port — the Semaphore endpoint is derived from the domain inside it."
  }
}

variable "max_parallel_tasks" {
  description = <<-EOT
    Semaphore's server-wide task concurrency ceiling. Each project's own cap
    (project.tf) is asserted to stay at or below it.

    Ansible's forks actually run in compose/docker-compose.yml's
    semaphore-runner service, sized for K=5 at mem_limit 8192m: an
    "all"-scoped template at forks=12 peaks around 250 MiB parent + 12 x 110
    MiB workers =~ 1.53 GiB, so 5 concurrent tasks need 7.66 GiB.
    This value and that mem_limit are one budget — raise this only in the
    same change that keeps mem_limit above K times that peak.

    Compose and this tofu root have no common runtime source to share a
    single value from (compose reads compose/.env at deploy time; this root
    reads TF_VAR_* from the run environment), so the default below and
    compose's own &max_parallel_tasks anchor are two literals by necessity.
    tests/max_parallel_tasks_contract.tftest.hcl fails `tofu test` if they
    drift; that test is wired into this repo's own CI (.github/workflows/ci-gate.yml,
    a local job — the shared org gate deliberately never runs `tofu test`).
  EOT
  type        = number
  default     = 5

  validation {
    condition     = var.max_parallel_tasks > 0
    error_message = "max_parallel_tasks must be positive; Semaphore's own default (unset) is 9999, effectively unbounded, which is never what this project wants."
  }
}

variable "recurring_jobs_enabled" {
  description = "Gate for the recurring status-post schedules declared in this root. Left false, applying this configuration creates every gated schedule disabled; the run environment sets it true once the playbook ships in the apps repository."
  type        = bool
  default     = false
}

