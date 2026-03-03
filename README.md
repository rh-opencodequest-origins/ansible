# Open Code Quest Origins - Ansible

## Prerequisites

Copy the example environment file and fill in your secrets:

```bash
cp .env-example .env
```

Edit `.env` with your values for Quay registry, ACS/StackRox, and OpenAI credentials.
The `.env` file is in `.gitignore` and will not be committed.

## Usage

Deploy a cluster using Make:

```bash
make <clustername>
```

Available clusters:
- `atlantis`
- `central`
- `gotham`
- `madripoor`
- `metropolis`
- `wakanda`

You can also pass extra Ansible variables:

```bash
make atlantis EXTRA_VARS="-e num_users=10"
```

Or run the playbook directly:

```bash
ansible-playbook playbooks/ocp4_workload_platform_engineering_workshop.yml \
  -e ACTION=create -e cluster=<clustername>
```

## Other Targets

| Target | Description |
|---|---|
| `make infra` | Deploy the infra cluster |
| `make showroom` | Start Showroom pipelines for teams 1-6 |
| `make clean` | Run the cleanup script |
| `make clean_quay_<cluster>` | Delete Quay repos for a cluster (requires `QUAY_API_BEARER_TOKEN` and `QUAY_API_HOST` in `.env`) |
