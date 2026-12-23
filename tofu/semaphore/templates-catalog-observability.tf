# ansible-observability templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_observability = {
    observability-cribl-stream = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "cribl_stream_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "Cribl Stream converge from ansible-observability."
    }
    observability-grafana = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "grafana_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "Grafana converge from ansible-observability."
    }
    observability-prometheus = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "prometheus_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Prometheus and network probe converge from ansible-observability."
    }
    observability-unifi-metrics = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "unifi_metrics_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "UniFi metrics converge from ansible-observability."
    }
  }
}
