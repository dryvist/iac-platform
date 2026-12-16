run "openbao_localhost_inventory_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "\"playbooks/openbao-rotate-approles\\.yml\",\\s*\"-i\",\\s*\"localhost,\",\\s*\"--limit\",\\s*\"localhost\"",
      file("${path.module}/../../../templates-openbao-standalone.tf")
    ))
    error_message = "The scheduled AppRole rotation must pass -i localhost, so the run targets localhost instead of paths under the checkout."
  }

  assert {
    condition = can(regex(
      "\"playbooks/openbao-seed-host-secret-zero\\.yml\",\\s*\"-i\",\\s*\"localhost,\",\\s*\"--limit\",\\s*\"localhost\"",
      file("${path.module}/../../../templates-openbao-standalone.tf")
    ))
    error_message = "The secret-zero seed must pass -i localhost, so the run targets localhost instead of paths under the checkout."
  }

  assert {
    condition = can(regex(
      "\"playbooks/openbao-rotate-approles\\.yml\",\\s*\"-i\",\\s*\"localhost,\",\\s*\"--limit\",\\s*\"localhost\"",
      file("${path.module}/../../../templates-openbao-rotate-groups.tf")
    ))
    error_message = "The media group rotation must pass -i localhost, so the run targets localhost instead of paths under the checkout."
  }

  assert {
    condition = can(regex(
      "\"-e\",\\s*\"openbao_rotate_domains=media\",\\s*\"-e\",\\s*\"rotate_kv_groups=media\"",
      file("${path.module}/../../../templates-openbao-rotate-groups.tf")
    ))
    error_message = "The media group rotation must scope both the AppRole domains and the KV rows to the media group, never every domain and row."
  }
}
