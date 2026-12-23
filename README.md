# Terraform Azure VM

This deploys a Linux VM on Azure with its network, firewall rule and a storage account.

## How I ran it
1. Ran `az login`, checked that I was pointing at the right subscription.
2. Created `terraform.tfvars` with `my_ip = "your.ip/32"`, storing my IP as a variable keeps it out of the repo.
3. Set the `public_key` path in `main.tf` to my own SSH public key. My key files have been put in `.gitignore`, because they mustn't be in the repo.
4. Ran `terraform init` then `terraform apply`.
5. Ran `terraform destroy` after I finished.

## Notes
West Europe refused new resources on my subscription, so I used Spain Central.
I was also not able to deploy standard B1s. They were not available to me and are retiring soon, so I chose Standard_B2ats_v2.
Storage accounts must be globally unique, so change it if you run this code.


![Resources deployed in Azure](in-azure.png)