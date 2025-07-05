# Root Makefile for orchestrating subproject Makefiles

.PHONY: tf-init tf-plan tf-apply tf-destroy app-build app-dev

tf-init:
	make -C terraform init

tf-plan:
	make -C terraform plan

tf-apply:
	make -C terraform apply

tf-destroy:
	make -C terraform destroy

app-build:
	make -C nextjs-app build

app-dev:
	make -C nextjs-app dev 