# Root Makefile for orchestrating subproject Makefiles

.PHONY: tf-init tf-plan tf-apply tf-destroy build export dev

tf-init:
	make -C terraform init

tf-plan:
	make -C terraform plan

tf-apply:
	make -C terraform apply

tf-destroy:
	make -C terraform destroy

build:
	make -C nextjs-app build

export:
	make -C nextjs-app export

dev:
	make -C nextjs-app dev 