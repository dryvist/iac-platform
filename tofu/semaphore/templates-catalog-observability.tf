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
    observability-ntfy = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "ntfy_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "ntfy converge from ansible-observability."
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
    observability-service-deadman = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "technitium_dns_group,traefik_group,haproxy_group,openbao_group,docker_vms,ntfy_group"
      tags             = "service_deadman"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Service deadman converge from ansible-observability, via --tags service_deadman."
    }
    observability-status = {
      repository       = "ansible-observability"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "status_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Status page converge from ansible-observability."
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
    observability-verify-grafana-dashboards = {
      repository       = "ansible-observability"
      playbook         = "playbooks/verify-grafana-dashboards.yml"
      runner           = local.smarthome_runner
      limit            = "grafana_group"
      mutating         = false
      schedule_enabled = true
      extra_args       = []
      description      = "Read-only check that provisioned dashboards are loaded."
    }
  }
}

moved {
  from = semaphoreui_project_template.ansible["apps-verify-grafana-dashboards"]
  to   = semaphoreui_project_template.ansible["observability-verify-grafana-dashboards"]
}

moved {
  from = semaphoreui_project_schedule.scheduled["apps-verify-grafana-dashboards"]
  to   = semaphoreui_project_schedule.scheduled["observability-verify-grafana-dashboards"]
}
