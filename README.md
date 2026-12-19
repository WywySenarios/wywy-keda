# wywy-keda

Shared KEDA operator installation for Wywy clusters and local development.

This repo owns the KEDA operator installation.
App repos or their deploy overlays own application-specific `ScaledObject` and `TriggerAuthentication` resources.

## Layout

- `Makefile` — local Helm installer for development clusters.
- `k8s/base/keda-application.yaml` — reusable Argo CD `Application` for the `kedacore/keda` Helm chart, release `keda`, namespace `keda`.
- `k8s/base/kustomization.yaml` — Kustomize base that exposes the Application.

The chart is pinned in `k8s/base/keda-application.yaml` (`targetRevision`).
Bump the pin there when upgrading KEDA.
The local installer reads the same pin.

## Local development

From the submodule root:

```sh
KUBECONFIG=~/.kube/configs/wc make local-install
```

## Argo CD

Add this repo as a Git submodule from the consumer repo root:

```sh
git submodule add -b main https://github.com/WywySenarios/wywy-keda.git k8s/base/infrastructure/keda
```

Include the Kustomize base from the consumer overlay:

```yaml
resources:
  - ../keda/k8s/base
```

The base Application uses `project: default` as a neutral placeholder.
Patch `spec.project` to the consumer's Argo CD `AppProject` (and adjust name or sync policy if needed) in the consumer overlay.
For example,

```yaml
patches:
  - target:
      kind: Application
      name: keda
    patch: |-
      - op: replace
        path: /spec/project
        value: wywy-prod
```

The Application installs KEDA into the `keda` namespace with Argo CD sync-wave `-1` so the operator is reconciled before workloads.
It enables `ServerSideApply=true` because the KEDA CRDs exceed the client-side apply annotation size limit.

Consumers must allow the KEDA Helm chart source `https://kedacore.github.io/charts` and `apiregistration.k8s.io/APIService` cluster resources in their `AppProject`.
