# Contract: only the catalog entries listed below may raise the task rail, each
# with exactly the listed rail_sec, as the first argument that templates.tf
# builds from it. No value may exceed the server ceiling in
# compose/docker-compose.yml, and the promotion entry uses the whole ceiling.
# Adding an entry means editing both lists in this file on purpose.
# Read as raw text, the same way max_parallel_tasks_contract.tftest.hcl does,
# for the reason given in fixtures/noop/main.tf.

run "promotion_rail_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = tonumber(regex(
      "&task_duration_ceiling_sec \"([0-9]+)\"",
      file("${path.module}/../../../../../compose/docker-compose.yml")
    )[0]) == 3600
    error_message = "compose/docker-compose.yml's &task_duration_ceiling_sec must be 3600, the allowance the ai-site-promotion template requests."
  }

  assert {
    condition = length(flatten([
      for f in fileset("${path.module}/../../..", "*.tf") :
      regexall("rail_sec\\s*=", file("${path.module}/../../../${f}"))
    ])) == 75
    error_message = "rail_sec may be set only by the seventy-four allowlisted catalog entries and once in templates.tf, which gives every other group template task_rail_default_sec."
  }

  assert {
    condition = merge([
      for f in fileset("${path.module}/../../..", "templates-catalog*.tf") : {
        for m in regexall(
          "(?m)^\\s*([A-Za-z0-9_-]+) = \\{[^{}]*?\\brail_sec\\s*=\\s*([0-9]+)",
          file("${path.module}/../../../${f}")
        ) : m[0] => tonumber(m[1])
      }
      ]...) == {
      "agent-evals-nightly"           = 3300
      "agent-evals-weekly"            = 3300
      "ai-laya-heldout"               = 1200
      "ai-site"                       = 1800
      "ai-site-promotion"             = 3600
      "ai-hermes-agent"               = 3600
      "ai-hermes-agent-wave-1"        = 3600
      "ai-hermes-agent-wave-2"        = 3600
      "ai-hermes-agent-wave-3"        = 3600
      "ai-hermes-agent-wave-rest"     = 3600
      "ai-hermes-config"              = 3600
      "ai-hermes-crons"               = 1200
      "ai-llm-serving"                = 2400
      "ai-llm-router"                 = 3600
      "ai-llm-gpu-profile"            = 3600
      "ai-benchmark-run"              = 3600
      "ai-llm-model-campaign-nightly" = 3300
      "ai-llm-gpu-container-trial"    = 1800
      "ai-llm-model-trial"            = 3600
      "apps-openbao-tagged"           = 3600
      "apps-openbao-rbac"             = 2700
      "apps-openbao-auth-methods"     = 2700
      "apps-vikunja"                  = 3600
      "apps-openbao-kv-seed"          = 2400
      "apps-openbao-rotators"         = 2400
      "apps-site"                     = 3600
      "apps-baseline-lxc"             = 3600
      "apps-log-policy"               = 1800
      "apps-media"                    = 3600
      "apps-media-rotate"             = 3600
      "apps-media-download"           = 2400
      "apps-node-exporter"            = 1800
      "apps-core-apps"                = 3600
      "apps-postgres-roles"           = 1800
      "apps-agent-sandbox"            = 1800
      "apps-hatchet"                  = 1800
      "apps-openhands"                = 1800
      "apps-cribl"                    = 2400
      "apps-cribl-packs"              = 1800
      "apps-status"                   = 1800
      "apps-collab"                   = 3600
      "apps-upgrade"                  = 3000
      "apps-upgrade-lxc-1"            = 3000
      "apps-upgrade-lxc-2"            = 3000
      "apps-upgrade-lxc-3"            = 3000
      "apps-upgrade-lxc-rest"         = 3000
      "apps-upgrade-vms"              = 3000
      "apps-leantime"                 = 2400
      "apps-zammad"                   = 1800
      "apps-github-runner"            = 2400
      "agents-agent-sandbox"          = 1800
      "agents-openhands"              = 1800
      "automation-hatchet"            = 1800
      "cicd-github-runner"            = 2400
      "cicd-github-runner-arc"        = 2400
      "hermes-agent"                  = 3600
      "llm-gpu-serving"               = 3600
      "llm-router"                    = 3600
      "observability-status"          = 1800
      "productivity-nautobot"         = 3600
      "productivity-vikunja"          = 3600
      "productivity-zammad"           = 1800
      "database-postgres"             = 3600
      "proxmox-site"                  = 3600
      "proxmox-nodes-upgrade-1"       = 3600
      "proxmox-nodes-upgrade-2"       = 3600
      "proxmox-nodes-upgrade-3"       = 3600
      "proxmox-nodes-upgrade-4"       = 3600
      "proxmox-nodes-check"           = 1800
      "proxmox-oci-app-upgrade"       = 3600
      "proxmox-ssh-ca-trust"          = 3600
      "splunk-site"                   = 960
      "smarthome-site"                   = 600
      "storage-proxmox-backup-server" = 1020
    }
    error_message = "The entries carrying rail_sec must be exactly agent-evals-nightly = 3300, agent-evals-weekly = 3300, ai-laya-heldout = 1200, ai-site = 1800, ai-site-promotion = 3600, ai-hermes-agent = 3600, ai-hermes-agent-wave-1 = 3600, ai-hermes-agent-wave-2 = 3600, ai-hermes-agent-wave-3 = 3600, ai-hermes-agent-wave-rest = 3600, ai-hermes-config = 3600, ai-hermes-crons = 1200, ai-llm-serving = 2400, ai-llm-router = 3600, ai-llm-gpu-profile = 3600, ai-benchmark-run = 3600, ai-llm-model-campaign-nightly = 3300, ai-llm-gpu-container-trial = 1800, ai-llm-model-trial = 3600, apps-openbao-tagged = 3600, apps-openbao-rbac = 2700, apps-openbao-auth-methods = 2700, apps-vikunja = 3600, apps-openbao-kv-seed = 2400, apps-openbao-rotators = 2400, apps-site = 3600, apps-baseline-lxc = 3600, apps-log-policy = 1800, apps-media = 3600, apps-media-rotate = 3600, apps-media-download = 2400, apps-node-exporter = 1800, apps-core-apps = 3600, apps-postgres-roles = 1800, apps-agent-sandbox = 1800, apps-hatchet = 1800, apps-openhands = 1800, apps-cribl = 2400, apps-cribl-packs = 1800, apps-status = 1800, apps-collab = 3600, apps-upgrade = 3000, apps-upgrade-lxc-1 = 3000, apps-upgrade-lxc-2 = 3000, apps-upgrade-lxc-3 = 3000, apps-upgrade-lxc-rest = 3000, apps-upgrade-vms = 3000, apps-leantime = 2400, apps-zammad = 1800, apps-github-runner = 2400, agents-agent-sandbox = 1800, agents-openhands = 1800, automation-hatchet = 1800, cicd-github-runner = 2400, cicd-github-runner-arc = 2400, hermes-agent = 3600, llm-gpu-serving = 3600, llm-router = 3600, observability-status = 1800, productivity-nautobot = 3600, productivity-vikunja = 3600, productivity-zammad = 1800, database-postgres = 3600, proxmox-site = 3600, proxmox-nodes-upgrade-1 = 3600, proxmox-nodes-upgrade-2 = 3600, proxmox-nodes-upgrade-3 = 3600, proxmox-nodes-upgrade-4 = 3600, proxmox-nodes-check = 1800, proxmox-oci-app-upgrade = 3600, proxmox-ssh-ca-trust = 3600 and splunk-site = 960, smarthome-site = 600, storage-proxmox-backup-server = 1020."
  }

  assert {
    condition = can(regex(
      "(?m)^  task_rail_default_sec = 420$",
      file("${path.module}/../../../task-rail.tf")
    ))
    error_message = "task_rail_default_sec must be 420, the slowest good run of most group templates plus 25 percent."
  }

  assert {
    condition = alltrue([
      for name in regexall("\"([a-z0-9-]+)\"", regex("task_rail_unmeasured = \\[([^\\]]*)\\]", file("${path.module}/../../../task-rail.tf"))[0]) :
      length(flatten([
        for f in fileset("${path.module}/../../..", "templates-catalog*.tf") :
        regexall("(?m)^    \"?${name[0]}\"? = \\{", file("${path.module}/../../../${f}"))
      ])) == 1
    ])
    error_message = "Every name in task_rail_unmeasured must be a catalog entry; a misspelt or removed one protects nothing."
  }

  assert {
    condition = length(flatten([
      for f in fileset("${path.module}/../../..", "*.tf") :
      regexall("\"--rail-sec=", file("${path.module}/../../../${f}"))
    ])) == 1
    error_message = "The --rail-sec flag may be written only once, as templates.tf's rail_sec prefix. A catalog entry must not hand-write it into extra_args, where it would sit after the template's own arguments."
  }

  assert {
    condition = can(regex(
      "arguments = concat\\(\\s*try\\(each\\.value\\.rail_sec, null\\) != null \\? \\[\"--rail-sec=",
      file("${path.module}/../../../templates.tf")
    ))
    error_message = "templates.tf must put the --rail-sec prefix first in the template arguments, the one position the wrapper honours."
  }

  assert {
    condition = alltrue([
      for m in concat([
        for f in fileset("${path.module}/../../..", "templates-catalog*.tf") :
        regexall("rail_sec\\s*=\\s*([0-9]+)", file("${path.module}/../../../${f}"))
      ]...) :
      tonumber(m[0]) <= tonumber(regex(
        "&task_duration_ceiling_sec \"([0-9]+)\"",
        file("${path.module}/../../../../../compose/docker-compose.yml")
      )[0])
    ])
    error_message = "No rail_sec may exceed the compose server ceiling; a rail above the ceiling is cut short by the server."
  }

  assert {
    condition = can(regex(
      "ai-site-promotion = \\{[\\s\\S]*?only_branch\\s*=\\s*\"develop\"[\\s\\S]*?rail_sec\\s*=\\s*3600",
      file("${path.module}/../../../templates-catalog-ai.tf")
    ))
    error_message = "The ai-site-promotion template must pin only_branch = \"develop\" and carry rail_sec = 3600."
  }
}
