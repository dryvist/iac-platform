# ansible-llm templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_llm = {
    llm-gpu-serving = {
      repository       = "ansible-llm"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "llm_gpu_group"
      tags             = "llm_gpu_serving"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "GPU serving converge from ansible-llm, via --tags llm_gpu_serving."
    }
    llm-llama-cpp = {
      repository       = "ansible-llm"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "llm_vllm_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "llama.cpp converge from ansible-llm."
    }
    llm-router = {
      repository       = "ansible-llm"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "llm_router_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "LLM router converge from ansible-llm."
    }
  }
}
