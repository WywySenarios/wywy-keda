SHELL := /bin/bash

KEDA_NAMESPACE ?= keda
KEDA_APP       ?= k8s/base/keda-application.yaml

.PHONY: local-install

# Install the pinned KEDA chart without Argo CD.
local-install:
	@version=$$(awk '/^[[:space:]]*targetRevision:/ {gsub(/"/, "", $$2); print $$2; exit}' "$(KEDA_APP)"); \
	helm repo add kedacore https://kedacore.github.io/charts --force-update; \
	helm repo update kedacore; \
	helm upgrade --install keda kedacore/keda \
		--namespace "$(KEDA_NAMESPACE)" --create-namespace \
		--version "$$version" \
		--wait --timeout 5m
