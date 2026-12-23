# ansible-llm templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_llm = {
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
  }
}
