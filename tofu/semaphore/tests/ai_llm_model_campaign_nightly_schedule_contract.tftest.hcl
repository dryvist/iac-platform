run "ai_llm_model_campaign_nightly_schedule_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "ai-llm-model-campaign-nightly = \\{[\\s\\S]*?repository\\s*=\\s*\"ansible-proxmox-ai\"[\\s\\S]*?playbook\\s*=\\s*\"playbooks/site.yml\"[\\s\\S]*?limit\\s*=\\s*\"llm-blackwell-7-96GB-medium\"[\\s\\S]*?tags\\s*=\\s*\"model_campaign\"[\\s\\S]*?mutating\\s*=\\s*true[\\s\\S]*?schedule_enabled\\s*=\\s*true[\\s\\S]*?extra_args\\s*=\\s*\\[",
      file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
    ))
    error_message = "The model campaign must use the released AI site playbook, campaign tag, fixed values, and mutating schedule."
  }

  assert {
    condition = alltrue([
      strcontains(file("${path.module}/../../../templates-catalog-ai-scheduled.tf"), "config_name=gbench/nightly"),
      strcontains(file("${path.module}/../../../templates-catalog-ai-scheduled.tf"), "artifact_id=qwen4-35b-a3b-ud-q6-k-xl"),
      strcontains(file("${path.module}/../../../templates-catalog-ai-scheduled.tf"), "benchmark_endpoint_root=https://{{machine|lower}}.{{lookup('ansible.builtin.env','PROXMOX_SUBDOMAIN')}}"),
      strcontains(file("${path.module}/../../../templates-catalog-ai-scheduled.tf"), "benchmark_cache_path={{hostvars[machine].container_models_cache_mount_path}}"),
      strcontains(file("${path.module}/../../../templates-catalog-ai-scheduled.tf"), "engine=llama_cpp model_size=size-medium concurrency_list=4 context_list=32768 power_cap_w=325"),
      strcontains(file("${path.module}/../../../templates-catalog-ai-scheduled.tf"), "llm_model_campaign_output_dir=/var/lib/semaphore/benchmark-envelopes"),
    ])
    error_message = "The model campaign must pin one supported recipe and resolve its endpoint and cache from inventory."
  }

  assert {
    condition = can(regex(
      "ai-llm-model-campaign-nightly\\s*=\\s*\"17 \\*/6 \\* \\* \\*\"",
      file("${path.module}/../../../schedules.tf")
      )) && can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-llm-model-campaign-nightly\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The model campaign must have its UTC cron and appear in the mutating schedule allowlist."
  }

  assert {
    condition = can(regex(
      "(?m)^\\s*project_max_parallel_tasks\\s*=\\s*merge\\(\\{ for p in local\\.semaphore_project_names : p => 1 \\}, \\{ ai = 2, apps = 3 \\}\\)\\s*(?:#.*)?$",
      file("${path.module}/../../../project.tf")
      )) && can(regex(
      "(?m)^\\s*max_parallel_tasks\\s*=\\s*local\\.project_max_parallel_tasks\\[each\\.value\\]\\s*(?:#.*)?$",
      file("${path.module}/../../../project.tf")
      )) && can(regex(
      "paused_schedules = \\[[^\\]]*\"ai-llm-model-campaign-nightly\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The ai project runs two tasks at once, so the model campaign schedule must stay paused: its runs must not overlap other GPU templates."
  }

  assert {
    condition = can(regex(
      "!t\\.mutating \\|\\| contains\\(local\\.scheduled_mutating_templates, k\\)",
      file("${path.module}/../../../schedules.tf")
      )) && can(regex(
      "try\\(local\\.ansible_template_refs\\[k\\]\\.deployed, false\\)",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must retain mutating-template and released-ref checks."
  }
}
