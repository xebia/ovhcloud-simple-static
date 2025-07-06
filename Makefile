# =============================================================================
# Terraform Infrastructure Management
# =============================================================================
.PHONY: tf-init tf-plan tf-apply tf-destroy

tf-init:
	make -C terraform init

tf-plan:
	make -C terraform plan

tf-apply:
	make -C terraform apply

tf-destroy:
	make -C terraform destroy

# =============================================================================
# Next.js Application Management
# =============================================================================
.PHONY: app-install app-build app-dev

app-install:
	make -C nextjs-app install

app-build:
	make -C nextjs-app build

app-dev:
	make -C nextjs-app dev 

# =============================================================================
# Deployment & AWS Profile Management
# =============================================================================
.PHONY: setup-profile deploy

setup-profile:
	sh setup-aws-profile.sh

deploy:
	sh upload-to-s3.sh
