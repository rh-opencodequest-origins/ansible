# Makefile for Ansible Platform Engineering Workshop

# Load .env file if it exists
ifneq (,$(wildcard .env))
  include .env
  export
endif

# Default cluster value
CLUSTER ?= atlantis

# Playbook path
PLAYBOOK = playbooks/ocp4_workload_platform_engineering_workshop.yml
INFRA_PLAYBOOK = playbooks/ocp4_workload_platform_engineering_workshop_infra_cluster.yaml

# Default action
ACTION ?= create

# Extra variables to pass to ansible-playbook (e.g. EXTRA_VARS="-e key=value")
EXTRA_VARS ?=

# Build -e flags from .env variables (only when set)
ENV_VARS :=
ifdef CENTRAL_QUAY_HOST
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_central_quay_host=$(CENTRAL_QUAY_HOST)
endif
ifdef CENTRAL_QUAY_ADMIN_USER
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_central_quay_admin_user=$(CENTRAL_QUAY_ADMIN_USER)
endif
ifdef CENTRAL_QUAY_ADMIN_PASSWORD
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_central_quay_admin_user_password=$(CENTRAL_QUAY_ADMIN_PASSWORD)
endif
ifdef STACKROX_TOKEN
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_stackrox_token=$(STACKROX_TOKEN)
endif
ifdef STACKROX_ENDPOINT
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_stackrox_endpoint=$(STACKROX_ENDPOINT)
endif
# OpenCodeQuest AI (set OPENCODEQUEST_OPENAI_* in .env; loaded via include .env above)
# Maps to ansible: ocp4_worklod_platform_engineering_workshop_opencodequest_openai_url|model|key
ifdef OPENCODEQUEST_OPENAI_URL
  ENV_VARS += -e ocp4_worklod_platform_engineering_workshop_opencodequest_openai_url=$(OPENCODEQUEST_OPENAI_URL)
endif
ifdef OPENCODEQUEST_OPENAI_MODEL
  ENV_VARS += -e ocp4_worklod_platform_engineering_workshop_opencodequest_openai_model=$(OPENCODEQUEST_OPENAI_MODEL)
endif
ifdef OPENCODEQUEST_OPENAI_KEY
  ENV_VARS += -e ocp4_worklod_platform_engineering_workshop_opencodequest_openai_key=$(OPENCODEQUEST_OPENAI_KEY)
endif
ifdef SHOWROOM_DEPLOYER_WETTY_AUTO_SSH
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_showroom_deployer_wetty_auto_ssh=$(SHOWROOM_DEPLOYER_WETTY_AUTO_SSH)
endif
ifdef SHOWROOM_DEPLOYER_WETTY_SSH_HOST
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_showroom_deployer_wetty_ssh_host=$(SHOWROOM_DEPLOYER_WETTY_SSH_HOST)
endif
ifdef SHOWROOM_DEPLOYER_WETTY_SSH_PORT
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_showroom_deployer_wetty_ssh_port=$(SHOWROOM_DEPLOYER_WETTY_SSH_PORT)
endif
ifdef SHOWROOM_DEPLOYER_WETTY_SSH_USER
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_showroom_deployer_wetty_ssh_user=$(SHOWROOM_DEPLOYER_WETTY_SSH_USER)
endif
ifdef SHOWROOM_DEPLOYER_WETTY_SSH_AUTH
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_showroom_deployer_wetty_ssh_auth=$(SHOWROOM_DEPLOYER_WETTY_SSH_AUTH)
endif
ifdef SHOWROOM_DEPLOYER_WETTY_SSH_PASS
  ENV_VARS += -e ocp4_workload_platform_engineering_workshop_showroom_deployer_wetty_ssh_pass=$(SHOWROOM_DEPLOYER_WETTY_SSH_PASS)
endif

.PHONY: help cluster atlantis central gotham madripoor wakanda infra metropolis clean_quay_all

help:

atlantis: CLUSTER=atlantis
atlantis: cluster

central: CLUSTER=central
central: cluster

gotham: CLUSTER=gotham
gotham: cluster

madripoor: CLUSTER=madripoor
madripoor: cluster

metropolis: CLUSTER=metropolis
metropolis: cluster

wakanda: CLUSTER=wakanda
wakanda: cluster


cluster:
	@start=$$(date); \
	ansible-playbook $(PLAYBOOK) -e ACTION=create -e cluster=$(CLUSTER) $(ENV_VARS) $(EXTRA_VARS); \
	end=$$(date); \
	echo "Start at $$start"; \
	echo "End   at $$end"

infra: 
	ansible-playbook $(INFRA_PLAYBOOK) -e ACTION=create

clean:
	./clean.sh

# showroom:
# 	for i in $$(seq 1 6); do \
# 		tkn pipeline start showroom-team$$i -n showroom-team$$i --last; \
# 	done

clean_quay_atlantis: CLUSTER=atlantis
clean_quay_atlantis: clean_quay

clean_quay_central: CLUSTER=central
clean_quay_central: clean_quay

clean_quay_gotham: CLUSTER=gotham
clean_quay_gotham: clean_quay

clean_quay_madripoor: CLUSTER=madripoor
clean_quay_madripoor: clean_quay

clean_quay_wakanda: CLUSTER=wakanda
clean_quay_wakanda: clean_quay

clean_quay_metropolis: CLUSTER=metropolis
clean_quay_metropolis: clean_quay

# Delete workshop Quay repos for every cluster (same repos as clean_quay per cluster)
clean_quay_all:
ifndef QUAY_API_BEARER_TOKEN
	$(error QUAY_API_BEARER_TOKEN is not set. Copy .env-example to .env and fill in the values.)
endif
ifndef QUAY_API_HOST
	$(error QUAY_API_HOST is not set. Copy .env-example to .env and fill in the values.)
endif
	@for cluster in atlantis central gotham madripoor metropolis wakanda; do \
	  $(MAKE) --no-print-directory clean_quay CLUSTER=$$cluster; \
	done

clean_quay:
ifndef QUAY_API_BEARER_TOKEN
	$(error QUAY_API_BEARER_TOKEN is not set. Copy .env-example to .env and fill in the values.)
endif
ifndef QUAY_API_HOST
	$(error QUAY_API_HOST is not set. Copy .env-example to .env and fill in the values.)
endif
	@for team in 1 2 3 4 5 6; do \
	  for svc in hero villain fight ; do \
	  	echo "Cleaning $(CLUSTER)/devteam$${team}-$${svc}" ; \
	    curl -X DELETE -H "Authorization: Bearer $(QUAY_API_BEARER_TOKEN)" \
	      "https://$(QUAY_API_HOST)/api/v1/repository/$(CLUSTER)/devteam$${team}-$${svc}" ; \
	  done ; \
	done


