resource "aws_instance" "main" {
  for_each = var.instances

  ami           = each.value.ami_id
  instance_type = each.value.instance_type
  subnet_id     = var.subnet_ids[each.value.subnet_key]
  private_ip    = each.value.private_ip

  vpc_security_group_ids = [
    var.security_group_ids[each.value.sg_key]
  ]

  associate_public_ip_address = true

  key_name = var.key_pair_names[each.value.key_pair]
  tags = {
    Name = each.value.instance_name
  }

  # SSH Connection
  connection {
    type        = "ssh"
    user        = each.value.ssh_user
    private_key = var.private_key_pems[each.value.key_pair]
    host        = self.public_ip
  }

  # Terraform Provisioners
  provisioner "file" {
    content     = var.private_key_pems[each.value.key_pair]
    destination = "/home/ubuntu/k8s-cluster-keypair.pem"
  }

  provisioner "remote-exec" {
    inline = each.value.commands
  }
}
