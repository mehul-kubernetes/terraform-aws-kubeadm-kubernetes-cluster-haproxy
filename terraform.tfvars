aws_region = "us-east-2"

vpcs = {
  k8s-cluster-vpc = {
    vpc_cidr = "173.30.0.0/16"
    vpc_name = "k8s-cluster-vpc"
  }
}

subnets = {
  k8s-cluster-public-subnet = {
    subnet_cidr       = "173.30.1.0/24"
    subnet_name       = "k8s-cluster-public-subnet-1"
    availability_zone = "us-east-2a"
    vpc_key           = "k8s-cluster-vpc"
  }
}

internet_gateways = {
  k8s-cluster-igw = {
    name    = "k8s-cluster-igw"
    vpc_key = "k8s-cluster-vpc"
  }
}

route_tables = {
  k8s-cluster-main-rt = {
    name    = "k8s-cluster-main-rt"
    vpc_key = "k8s-cluster-vpc"
    igw_key = "k8s-cluster-igw"
  }
}

route_table_associations = {
  k8s-cluster-public-association-1 = {
    subnet_key      = "k8s-cluster-public-subnet"
    route_table_key = "k8s-cluster-main-rt"
  }
}

security_groups = {
  k8s-cluster-sg = {
    sg_name     = "k8s-cluster-sg"
    description = "Security group for Kubernetes cluster"
    vpc_key     = "k8s-cluster-vpc"

    ingress_rules = [
      {
        description = "Allow SSH"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow Kubernetes API Server"
        from_port   = 6443
        to_port     = 6443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow Etcd Client Communication"
        from_port   = 2379
        to_port     = 2379
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow Etcd Peer Communication"
        from_port   = 2380
        to_port     = 2380
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow Kubernetes Kubelet API"
        from_port   = 10250
        to_port     = 10250
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow ICMP Ping"
        from_port   = 8
        to_port     = 0
        protocol    = "icmp"
        cidr_blocks = ["0.0.0.0/0"]
      },
    ]

    egress_rules = [
      {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  }
}

key_pairs = {
  k8s-cluster-keypair = {
    key_name = "k8s-cluster-keypair"
  }
}

instances = {

  haproxy = {

    ami_id        = "ami-03a112ae6a20795ec"
    instance_type = "t3.medium"
    subnet_key    = "k8s-cluster-public-subnet"
    sg_key        = "k8s-cluster-sg"
    key_pair      = "k8s-cluster-keypair"
    instance_name = "haproxy"
    private_ip    = "173.30.1.10"

    ssh_user = "ubuntu"

    commands = [
      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/config-haproxy.sh",
      "sudo sh config-haproxy.sh",
    ]
  }

  controlplane01 = {

    ami_id        = "ami-03a112ae6a20795ec"
    instance_type = "t3.medium"
    subnet_key    = "k8s-cluster-public-subnet"
    sg_key        = "k8s-cluster-sg"
    key_pair      = "k8s-cluster-keypair"
    instance_name = "controlplane01"
    private_ip    = "173.30.1.11"

    ssh_user = "ubuntu"

    commands = [
      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/config-controlplane01.sh",
      "sudo sh config-controlplane01.sh",
    ]
  }

  controlplane02 = {

    ami_id        = "ami-03a112ae6a20795ec"
    instance_type = "t3.medium"
    subnet_key    = "k8s-cluster-public-subnet"
    sg_key        = "k8s-cluster-sg"
    key_pair      = "k8s-cluster-keypair"
    instance_name = "controlplane02"
    private_ip    = "173.30.1.12"

    ssh_user = "ubuntu"

    commands = [
      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/config-controlplane02.sh",
      "sudo sh config-controlplane02.sh",

      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/join-controlplane02-token.sh",
      "sudo sh join-controlplane02-token.sh",
    ]
  }
  controlplane03 = {

    ami_id        = "ami-03a112ae6a20795ec"
    instance_type = "t3.medium"
    subnet_key    = "k8s-cluster-public-subnet"
    sg_key        = "k8s-cluster-sg"
    key_pair      = "k8s-cluster-keypair"
    instance_name = "controlplane03"
    private_ip    = "173.30.1.13"

    ssh_user = "ubuntu"

    commands = [
      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/config-controlplane03.sh",
      "sudo sh config-controlplane03.sh",

      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/join-controlplane03-token.sh",
      "sudo sh join-controlplane03-token.sh",
    ]
  }

  workernode01 = {

    ami_id        = "ami-03a112ae6a20795ec"
    instance_type = "t3.micro"
    subnet_key    = "k8s-cluster-public-subnet"
    sg_key        = "k8s-cluster-sg"
    key_pair      = "k8s-cluster-keypair"
    instance_name = "workernode01"
    private_ip    = "173.30.1.14"

    ssh_user = "ubuntu"

    commands = [
      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/config-workernode01.sh",
      "sudo sh config-workernode01.sh",

      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/join-workernode01-token.sh",
      "sudo sh join-workernode01-token.sh",
    ]
  }

  workernode02 = {

    ami_id        = "ami-03a112ae6a20795ec"
    instance_type = "t3.micro"
    subnet_key    = "k8s-cluster-public-subnet"
    sg_key        = "k8s-cluster-sg"
    key_pair      = "k8s-cluster-keypair"
    instance_name = "workernode02"
    private_ip    = "173.30.1.15"

    ssh_user = "ubuntu"

    commands = [
      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/config-workernode02.sh",
      "sudo sh config-workernode02.sh",

      "sudo wget https://raw.githubusercontent.com/mehul-kubernetes/k8scluster-config-scripts/refs/heads/main/haproxy/aws/join-workernode02-token.sh",
      "sudo sh join-workernode02-token.sh"
    ]
  }
}
