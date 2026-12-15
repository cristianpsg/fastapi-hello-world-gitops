# fastapi-hello-world-gitops

Desired state for the services below, synced by Argo CD. Each service has its own ApplicationSet and pipeline.

| Service | Source repo | Files | Environments |
| --- | --- | --- | --- |
| fastapi-hello-world | [fastapi-hello-world](https://github.com/cristianpsg/fastapi-hello-world) | `envs/<env>/` | dev, prod |
| login-mockup | [login-mockup](https://github.com/cristianpsg/login-mockup) | `login-mockup/envs/<env>/` | dev |

## Environments

| Service | Environment | Namespace | Host | Updated by |
| --- | --- | --- | --- | --- |
| fastapi-hello-world | dev | `development` | `fastapi-dev.enubilo.opik.net` | pull request builds |
| fastapi-hello-world | prod | `production` | `fastapi.enubilo.opik.net` | releases |
| login-mockup | dev | `development` | `login.enubilo.opik.net` | pull request builds |

Under each service's `envs/<env>/` folder:

- `config.yaml`: [generic-service](https://github.com/cristianpsg/helm-charts) chart version (changed by PR; try dev first)
- `values.yaml`: Helm values (`image.tag` is set by the pipeline)

## One-time setup

```bash
./argocd/bootstrap.sh
```

Needs Argo CD 2.6 or later in the `argocd` namespace. A service added later only needs its own ApplicationSet applied:
`kubectl apply -f argocd/login-mockup-applicationset.yaml`. Prod shows an error until the first release replaces its `0.0.0` image tag.

## Rollback

Revert the deploy commit and push. Argo CD syncs the previous version.
