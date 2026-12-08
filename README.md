# fastapi-hello-world-gitops

Desired state for [fastapi-hello-world](https://github.com/cristianpsg/fastapi-hello-world), synced by Argo CD.

| Environment | Namespace | Host | Updated by |
| --- | --- | --- | --- |
| dev | `fastapi-dev` | `fastapi-dev.local` | pull request builds |
| prod | `fastapi-prod` | `fastapi.local` | releases |

- `envs/<env>/config.yaml`: chart version (set by the pipeline)
- `envs/<env>/values.yaml`: Helm values (`image.tag` is set by the pipeline)

## One-time setup

```bash
./argocd/bootstrap.sh
```

Needs Argo CD 2.6 or later in the `argocd` namespace. An environment shows a sync error until its first deploy replaces `0.0.0`.

## Rollback

Revert the deploy commit and push. Argo CD syncs the previous version.
