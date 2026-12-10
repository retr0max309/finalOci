import os
import sys
import time
import oci

instance_id, commit = sys.argv[1:3]
config = {
    "user": os.environ["OCI_USER_OCID"],
    "fingerprint": os.environ["OCI_FINGERPRINT"],
    "key_file": os.environ["OCI_PRIVATE_KEY_PATH"],
    "tenancy": os.environ["OCI_TENANCY_OCID"],
    "region": os.environ["OCI_REGION"],
}
oci.config.validate_config(config)
client = oci.compute_instance_agent.ComputeInstanceAgentClient(config)
model = oci.compute_instance_agent.models
script = f'''#!/usr/bin/env bash
set -euo pipefail
sudo -n /usr/local/sbin/finaloci-release {commit}
'''
details = model.CreateInstanceAgentCommandDetails(
    compartment_id=config["tenancy"], execution_time_out_in_seconds=1800,
    display_name=f"finalOci deploy {commit[:12]}",
    target=model.InstanceAgentCommandTarget(instance_id=instance_id),
    content=model.InstanceAgentCommandContent(
        source=model.InstanceAgentCommandSourceViaTextDetails(text=script),
        output=model.InstanceAgentCommandOutputViaTextDetails(),
    ),
)
command_id = client.create_instance_agent_command(details).data.id
for _ in range(225):
    execution = client.get_instance_agent_command_execution(command_id, instance_id).data
    if execution.lifecycle_state in {"SUCCEEDED", "FAILED", "TIMED_OUT", "CANCELED"}:
        content = execution.content
        print(getattr(content, "text", "") or getattr(content, "message", ""))
        if execution.lifecycle_state != "SUCCEEDED" or getattr(content, "exit_code", 1) != 0:
            raise RuntimeError(f"Deployment failed: {execution.lifecycle_state}")
        break
    time.sleep(8)
else:
    raise TimeoutError("OCI Run Command timed out")
