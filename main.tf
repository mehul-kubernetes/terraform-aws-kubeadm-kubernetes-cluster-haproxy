
module "vpc" {
  source = "./modules/01-vpc"

  vpcs                     = var.vpcs
  subnets                  = var.subnets
  internet_gateways        = var.internet_gateways
  route_tables             = var.route_tables
  route_table_associations = var.route_table_associations
}


module "security_group" {
  source = "./modules/02-securitygroup"

  security_groups = var.security_groups
  vpc_ids         = module.vpc.vpc_ids
}


module "key_pair" {
  source = "./modules/03-keypair"

  key_pairs = var.key_pairs
}

module "haproxy" {
  source = "./modules/04-ec2"

  instances          = { haproxy = var.instances["haproxy"] }
  subnet_ids         = module.vpc.subnet_ids
  security_group_ids = module.security_group.security_group_ids
  key_pair_names     = module.key_pair.key_pair_names
  private_key_pems   = module.key_pair.private_key_pems
}

module "controlplane01" {
  source = "./modules/04-ec2"

  depends_on = [module.haproxy]

  instances          = { controlplane01 = var.instances["controlplane01"] }
  subnet_ids         = module.vpc.subnet_ids
  security_group_ids = module.security_group.security_group_ids
  key_pair_names     = module.key_pair.key_pair_names
  private_key_pems   = module.key_pair.private_key_pems
}

module "controlplane02" {
  source = "./modules/04-ec2"

  depends_on = [module.controlplane01]

  instances          = { controlplane02 = var.instances["controlplane02"] }
  subnet_ids         = module.vpc.subnet_ids
  security_group_ids = module.security_group.security_group_ids
  key_pair_names     = module.key_pair.key_pair_names
  private_key_pems   = module.key_pair.private_key_pems
}

module "controlplane03" {
  source = "./modules/04-ec2"

  depends_on = [module.controlplane02]

  instances          = { controlplane03 = var.instances["controlplane03"] }
  subnet_ids         = module.vpc.subnet_ids
  security_group_ids = module.security_group.security_group_ids
  key_pair_names     = module.key_pair.key_pair_names
  private_key_pems   = module.key_pair.private_key_pems
}

module "workernode01" {
  source = "./modules/04-ec2"

  depends_on = [module.controlplane03]

  instances          = { workernode01 = var.instances["workernode01"] }
  subnet_ids         = module.vpc.subnet_ids
  security_group_ids = module.security_group.security_group_ids
  key_pair_names     = module.key_pair.key_pair_names
  private_key_pems   = module.key_pair.private_key_pems
}

module "workernode02" {
  source = "./modules/04-ec2"

  depends_on = [module.workernode01]

  instances          = { workernode02 = var.instances["workernode02"] }
  subnet_ids         = module.vpc.subnet_ids
  security_group_ids = module.security_group.security_group_ids
  key_pair_names     = module.key_pair.key_pair_names
  private_key_pems   = module.key_pair.private_key_pems
}

