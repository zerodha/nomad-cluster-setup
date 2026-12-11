# Set to ensure instance type exists
data "aws_ec2_instance_type" "type" {
  instance_type = var.instance_type
}

data "aws_ami" "nomad" {
  filter {
    name   = "image-id"
    values = [var.ami]
  }
}

data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "cloudinit_config" "config" {
  gzip          = false
  base64_encode = false

  # Cloud-init runs scripts in filename order. The extra script runs first.
  part {
    filename     = "10-extra-script.sh"
    content_type = "text/x-shellscript"
    merge_type   = "str(append)"
    content = var.extra_script_content != "" ? var.extra_script_content : (
      var.extra_script != "" ? file(var.extra_script) : "#!/bin/bash"
    )
  }

  part {
    filename     = "20-setup-client.sh"
    content_type = "text/x-shellscript"
    content      = local.setup_client
  }
}
