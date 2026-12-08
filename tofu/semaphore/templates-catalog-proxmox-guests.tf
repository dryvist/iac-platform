# Guest lifecycle templates for ansible-proxmox, kept in their own file
# because templates-catalog-proxmox.tf is at the 12KB File Size gate. See
# templates-catalog.tf for field docs and templates-catalog-proxmox-facts.tf
# for the pattern these follow.

locals {
  ansible_templates_proxmox_guests = {
    # One power action on one guest by VMID; the node is read from live
    # placement by the playbook. Entry is guest-power.yml, which needs no tag.
    proxmox-guest-power = {
      repository       = "ansible-proxmox"
      playbook         = "playbooks/guest-power.yml"
      limit            = "proxmox"
      mutating         = true
      schedule_enabled = false
      survey_vars = [
        {
          name        = "guest_power_vmid"
          title       = "Guest VMID"
          description = "Guest VMID. Guest actions only."
          required    = false
          type        = "string"
        },
        {
          name        = "guest_power_type"
          title       = "Guest type"
          description = "qemu or lxc. Guest actions only."
          required    = false
          type        = "enum"
          enum_values = {
            qemu = "qemu"
            lxc  = "lxc"
          }
        },
        {
          name        = "guest_power_action"
          title       = "Power action"
          description = "Action to run; reset is qemu only."
          required    = true
          type        = "enum"
          enum_values = { start = "start", stop = "stop", shutdown = "shutdown", reboot = "reboot", reset = "reset", startall = "startall", stopall = "stopall" }
        },
        {
          name        = "guest_power_node"
          title       = "Node"
          description = "Proxmox inventory host. startall and stopall only."
          required    = false
          type        = "string"
        },
        {
          name        = "guest_power_vms"
          title       = "VMIDs"
          description = "Optional comma VMIDs. Blank means every guest on the node."
          required    = false
          type        = "string"
        },
      ]
      description = "Power action on one guest by VMID, or startall and stopall on one node."
    }

    proxmox-guest-recovery = {
      repository       = "ansible-proxmox"
      playbook         = "playbooks/guest-recovery.yml"
      limit            = "proxmox"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      survey_vars = [
        {
          name        = "node"
          title       = "Node"
          description = "Inventory host name from the proxmox group."
          required    = true
          type        = "string"
        },
        {
          name        = "vmid"
          title       = "VMID"
          description = "Numeric VMID of the guest to recover."
          required    = true
          type        = "string"
        },
        {
          name        = "mode"
          title       = "Recovery mode"
          description = "Select a service-unit action or a guest restart."
          required    = true
          type        = "enum"
          enum_values = {
            unit-stop     = "unit-stop"
            unit-kill     = "unit-kill"
            guest-restart = "guest-restart"
          }
        },
        {
          name        = "unit"
          title       = "Service unit"
          description = "Required for unit-stop and unit-kill; include the .service suffix."
          required    = false
          type        = "string"
        },
        {
          name        = "reason"
          title       = "Reason"
          description = "Required and included in the task output."
          required    = true
          type        = "string"
        },
        {
          name        = "memory_headroom_mb"
          title       = "Temporary memory headroom (MB)"
          description = "Optional positive headroom for unit-kill; the original setting is restored."
          required    = false
          type        = "string"
        },
      ]
      description = "Run a bounded unit stop, unit cgroup kill, or guest restart on one selected inventory node."
    }

    # Survey names are the playbook's own pve_guest_snapshot_* variables, which
    # is why they carry a prefix the sibling guest templates do not.
    proxmox-guest-snapshot = {
      repository       = "ansible-proxmox"
      playbook         = "playbooks/guest-snapshot.yml"
      limit            = "localhost"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      survey_vars = [
        {
          name        = "pve_guest_snapshot_vmid"
          title       = "Guest VMID"
          description = "Numeric VMID of the guest to snapshot."
          required    = true
          type        = "string"
        },
        {
          name        = "pve_guest_snapshot_name"
          title       = "Snapshot name"
          description = "Name of the snapshot to take or remove."
          required    = true
          type        = "string"
        },
        {
          name        = "pve_guest_snapshot_description"
          title       = "Snapshot description"
          description = "Optional description stored with the snapshot."
          required    = false
          type        = "string"
        },
        {
          name        = "pve_guest_snapshot_state"
          title       = "State"
          description = "present takes the snapshot, absent removes it; defaults to present."
          required    = false
          type        = "enum"
          enum_values = {
            present = "present"
            absent  = "absent"
          }
        },
        {
          name        = "pve_guest_snapshot_vmstate"
          title       = "Snapshot memory"
          description = "true snapshots the guest memory state too; defaults to false."
          required    = false
          type        = "enum"
          enum_values = {
            false = "false"
            true  = "true"
          }
        },
      ]
      description = "Take (present) or remove (absent) a named snapshot of one Proxmox guest by vmid."
    }

    proxmox-benchmark-client = {
      repository       = "ansible-proxmox"
      playbook         = "playbooks/benchmark-client.yml"
      limit            = "proxmox"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      survey_vars = [
        {
          name        = "node"
          title       = "Node"
          description = "Inventory host name from the proxmox group."
          required    = true
          type        = "string"
        },
        {
          name        = "vmid"
          title       = "Client VMID"
          description = "Numeric VMID reserved for the benchmark client."
          required    = true
          type        = "string"
        },
        {
          name        = "gpu_guest_vmid"
          title       = "GPU guest VMID"
          description = "Numeric VMID used to derive the bridge, VLAN, and storage settings."
          required    = true
          type        = "string"
        },
        {
          name        = "state"
          title       = "State"
          description = "Create and configure the client, or destroy a tagged client."
          required    = true
          type        = "enum"
          enum_values = {
            present = "present"
            absent  = "absent"
          }
        },
        {
          name        = "cores"
          title       = "CPU cores"
          description = "Client CPU allocation; required when state is present."
          required    = false
          type        = "string"
        },
        {
          name        = "memory_mb"
          title       = "Memory (MB)"
          description = "Client memory allocation; required when state is present."
          required    = false
          type        = "string"
        },
        {
          name        = "disk_gb"
          title       = "Root disk (GB)"
          description = "Client root disk allocation; required when state is present."
          required    = false
          type        = "string"
        },
        {
          name        = "template"
          title       = "LXC template"
          description = "Existing Proxmox container template; required when state is present."
          required    = false
          type        = "string"
        },
        {
          name        = "images"
          title       = "Images"
          description = "Optional JSON array of digest-pinned images to pre-pull."
          required    = false
          type        = "string"
        },
        {
          name        = "tools"
          title       = "Tool versions"
          description = "Optional JSON object with pinned uv and node versions."
          required    = false
          type        = "string"
        },
        {
          name        = "engine_url"
          title       = "Engine URL"
          description = "OpenAI-compatible engine base URL ending in /v1; required when state is present."
          required    = false
          type        = "string"
        },
      ]
      description = "Create, configure, verify, or safely destroy one tagged benchmark client on a selected Proxmox node."
    }
  }
}
