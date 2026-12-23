# ansible-database templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_database = {
    database-postgres = {
      repository       = "ansible-database"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "postgres_group,postgres_ai_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      # Two clusters, one member after the other: the leader comes last.
      rail_sec    = 3600
      description = "PostgreSQL converge from ansible-database."
    }
    database-qdrant = {
      repository       = "ansible-database"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "qdrant_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Qdrant converge from ansible-database."
    }
  }
}
