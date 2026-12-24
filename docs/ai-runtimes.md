# AI runtimes

An AI runtime is a GPU environment, such as JupyterLab with PyTorch, started from a
runtime template on a pricing plan you choose. AI runtimes are addressed by ID.

| Capability | Commands |
| --- | --- |
| [Choose a template and plan](#choose-a-template-and-plan) | `airuntime template get`, `billing products get` |
| [Create a runtime](#create-a-runtime) | `airuntime create` (`--persist-root-filesystem` to keep files across stop and start) |
| [Manage runtimes](#manage-runtimes) | `airuntime get / metrics / stop / start / delete` |

## Choose a template and plan

```sh
neev-cli airuntime template get                 # the platform catalogue
neev-cli airuntime template get --org <org-id>  # your organization's own templates
neev-cli billing products get                   # plans and prices
```

## Create a runtime

```sh
neev-cli airuntime create --name notebook --region <region> \
  --template-id tpl-jupyterlab-pytorch \
  --gpu-config-id <gpu-config-id> --plan-id <plan-id> --gpu-count 1
```

Add `--ssh-key` (repeatable) to install your public keys, and `--storage-gb N` for a new
network volume or `--volume-id ID` to use an existing one. Add `--persist-root-filesystem`
to keep files, installed packages and configuration across stop and start (on-demand plans
only; it can't be changed later). For environment variables or other settings, write the
full request as JSON and pass it with `--filename runtime.json`.

## Manage runtimes

```sh
neev-cli airuntime get                          # every runtime in the project
neev-cli airuntime get <airuntime-id>
neev-cli airuntime metrics <airuntime-id>       # utilization
neev-cli airuntime stop <airuntime-id> --wait     # release the GPU; compute charges stop
neev-cli airuntime start <airuntime-id> --wait    # on a new GPU; compute charges resume
neev-cli airuntime delete <airuntime-id> --yes
```

Only on-demand runtimes can be stopped and started. Stopping keeps the network storage
and configuration; anything outside the storage mount is lost, unless the runtime was
created with `--persist-root-filesystem`, which saves it first. Such a runtime is deleted
with its saved files after 7 days stopped; its network volume is kept. A restarted runtime's
public IP address may change.

If saving the files fails, the runtime stays Running: stop it again, or pass `--force-stop`
to stop without them. If restoring them fails, it goes back to Stopped: start it again, or
pass `--force-start` to start without them, which deletes the saved copy.

See the [command reference](./command-reference.md#ai-runtimes) for every flag.
