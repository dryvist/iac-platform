# Scheduled ansible-proxmox-ai templates. Kept apart from the on-demand
# catalog to keep both Terraform files below the repository size gate.

locals {
  ansible_templates_ai_scheduled = {
    ai-laya-finetune-collect = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "llm_classify"
      tags             = "laya_systemone"
      mutating         = true
      schedule_enabled = false
      extra_args = [
        "--extra-vars",
        "laya_systemone_finetune_enabled=true laya_systemone_finetune_action=collect",
      ]
      description = "Collect detached Laya fine-tune jobs and restore services."
    }

    agent-evals-nightly = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/agent-evals-nightly.yml"
      limit            = "localhost"
      mutating         = true
      schedule_enabled = true
      rail_sec         = 3300
      description      = "Runs the nightly agent eval matrix; results go to Splunk."
    }

    agent-evals-weekly = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/agent-evals-nightly.yml"
      limit            = "localhost"
      mutating         = true
      schedule_enabled = true
      rail_sec         = 3300
      extra_args = [
        "--extra-vars",
        "agent_evals_mode=weekly",
      ]
      description = "Runs the weekly agent eval pass (4 runs on the production model); results go to Splunk. The 10-run acceptance proof is a manual campaign."
    }

    # Fixed inputs keep the unattended run to one recipe on the medium llama.cpp
    # lane. The wrapper appends localhost to the selected target limit.
    ai-llm-model-campaign-nightly = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "llm-blackwell-7-96GB-medium"
      tags             = "model_campaign"
      mutating         = true
      schedule_enabled = true
      rail_sec         = 3300
      extra_args = [
        "--extra-vars",
        "config_name=gbench/nightly artifact_id=qwen4-35b-a3b-ud-q6-k-xl machine=llm-blackwell-7-96GB-medium benchmark_endpoint_root=https://{{machine|lower}}.{{lookup('ansible.builtin.env','PROXMOX_SUBDOMAIN')}} benchmark_cache_path={{hostvars[machine].container_models_cache_mount_path}} engine=llama_cpp model_size=size-medium concurrency_list=4 context_list=32768 power_cap_w=325 llm_model_campaign_output_dir=/var/lib/semaphore/benchmark-envelopes",
      ]
      description = "Run the gbench Golden Set and quick MMLU-Pro recipe every 6 hours on the medium llama.cpp lane."
    }
  }
}
