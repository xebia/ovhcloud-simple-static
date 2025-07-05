TFVARS=variables.tfvars
SECRETS=secrets.tfvars

.PHONY: init plan apply destroy

init:
	terraform init

plan:
	terraform plan -var-file=$(TFVARS) -var-file=$(SECRETS)

apply:
	terraform apply -var-file=$(TFVARS) -var-file=$(SECRETS)

destroy:
	terraform destroy -var-file=$(TFVARS) -var-file=$(SECRETS) 