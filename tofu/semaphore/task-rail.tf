# DO NOT RAISE A NUMBER HERE, OR ANY rail_sec, TO GET A RUN THROUGH. A run that
# is stopped at its limit has a real cause: a slow step, a hung download, a dead
# host. Find it in the run's output and fix it there. Until then the queue behind
# the run moves on, which is what the limit is for.
#
# The task rail: a group repository's template gets task_rail_default_sec, the
# slowest good real run of most of them plus 25 percent, in whole minutes. An
# entry that needs longer sets rail_sec with its measured time, 900 at the most:
# a run that takes more than 15 minutes is stopped, and its cause is found. A
# template with no good real run to measure (the generated homelab-apps/ ones
# included), and one of the three monoliths, keeps the wrapper's own 900 seconds.
locals {
  task_rail_default_sec = 420
  task_rail_unmeasured = [
    "agents-agent-guest",
    "agents-agent-sandbox",
    "agents-openhands",
    "automation-crawl4ai",
    "automation-dify",
    "automation-hatchet",
    "automation-langgraph",
    "automation-n8n",
    "cicd-github-runner",
    "cicd-github-runner-arc",
    "database-postgres",
    "database-qdrant",
    "hermes-agent",
    "hermes-hindsight",
    "hermes-proxy",
    "hermes-ui",
    "llm-gpu-serving",
    "llm-llama-cpp",
    "llm-router",
    "observability-ntfy",
    "observability-service-deadman",
    "observability-status",
    "productivity-nautobot",
    "productivity-vikunja",
    "productivity-youtrack",
    "productivity-zammad",
    "splunk-search-head",
    "splunk-weekly-update",
    "storage-object-storage",
  ]
  task_rail_monoliths = ["ansible-proxmox", "ansible-proxmox-ai", "ansible-proxmox-apps"]

  task_rail = {
    for name, t in local.ansible_templates : name => try(t.rail_sec, (
      contains(local.task_rail_unmeasured, name) || startswith(name, "homelab-apps/") || contains(local.task_rail_monoliths, t.repository)
      ? null : local.task_rail_default_sec
    ))
  }

  # The highest limit a template may have. templates.tf refuses the plan above it.
  # Stopping a node midway through its upgrade or restart does more harm than waiting.
  task_rail_max_sec = {
    for name, t in local.ansible_templates : name => (
      contains(local.task_rail_monoliths, t.repository) || contains([
        "proxmox-nodes-upgrade-1", "proxmox-nodes-upgrade-2", "proxmox-nodes-upgrade-3", "proxmox-nodes-upgrade-4",
      ], name) ? 3600 : 900
    )
  }
}
