# fastapi-hello-world-gitops

Desired state for [fastapi-hello-world](https://github.com/cristianpsg/fastapi-hello-world), synced by Argo CD.

| Environment | Namespace | Host | Updated by |
| --- | --- | --- | --- |
| dev | `fastapi-dev` | `fastapi-dev.local` | pull request builds |
| prod | `fastapi-prod` | `fastapi.local` | releases |

- `envs/<env>/config.yaml`: [generic-service](https://github.com/cristianpsg/helm-charts) chart version (changed by PR; try dev first)
- `envs/<env>/values.yaml`: Helm values (`image.tag` is set by the pipeline)

## One-time setup

```bash
./argocd/bootstrap.sh
```

Needs Argo CD 2.6 or later in the `argocd` namespace. Prod shows an error until the first release replaces its `0.0.0` image tag.

## Rollback

Revert the deploy commit and push. Argo CD syncs the previous version.
