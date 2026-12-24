# The task rail: a group repository's template gets task_rail_default_sec, the
# slowest good real run of most of them plus 25 percent, in whole minutes. An
# entry that needs longer sets rail_sec with its measured time. A template with
# no good real run to measure (the generated homelab-apps/ ones included), and
# one of the three monoliths, keeps the
# wrapper's own 900 seconds: a rail that is too short stops a changing run midway.
locals {
  task_rail_default_sec = 420
  task_rail_unmeasured = [
    "agents-agent-guest",
    "automation-crawl4ai",
    "automation-dify",
    "automation-langgraph",
    "automation-n8n",
    "database-qdrant",
    "hermes-hindsight",
    "hermes-proxy",
    "hermes-ui",
    "llm-llama-cpp",
    "observability-ntfy",
    "observability-service-deadman",
    "productivity-youtrack",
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
}
