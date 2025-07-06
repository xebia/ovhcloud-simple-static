.PHONY: tf-init tf-plan tf-apply tf-destroy app-install app-build app-dev deploy

tf-init:
	make -C terraform init

tf-plan:
	make -C terraform plan

tf-apply:
	make -C terraform apply

tf-destroy:
	make -C terraform destroy

app-install:
	make -C nextjs-app install

app-build:
	make -C nextjs-app build

app-dev:
	make -C nextjs-app dev 

deploy:
	sh upload-to-s3.sh
