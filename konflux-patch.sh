#! /bin/bash

set -e

export MULTICLUSTER_GLOBAL_HUB_AGENT_STAGE_IMAGE=quay.io/redhat-user-workloads/acm-multicluster-glo-tenant/multicluster-global-hub-agent-globalhub-1-7@sha256:c92867baab72f99026f480446c565cc0598615884c579c1b5633606d0a1058b0
export MULTICLUSTER_GLOBAL_HUB_AGENT_IMAGE="registry.redhat.io/multicluster-globalhub/multicluster-globalhub-agent-rhel9@${MULTICLUSTER_GLOBAL_HUB_AGENT_STAGE_IMAGE##*@}"

export MULTICLUSTER_GLOBAL_HUB_MANAGER_STAGE_IMAGE=quay.io/redhat-user-workloads/acm-multicluster-glo-tenant/multicluster-global-hub-manager-globalhub-1-7@sha256:d7b9c861d060f196713654a1efa68a19d1272ddaabeb33b0f81b86e2749eb005
export MULTICLUSTER_GLOBAL_HUB_MANAGER_IMAGE="registry.redhat.io/multicluster-globalhub/multicluster-globalhub-manager-rhel9@${MULTICLUSTER_GLOBAL_HUB_MANAGER_STAGE_IMAGE##*@}"

export MULTICLUSTER_GLOBAL_HUB_OPERATOR_STAGE_IMAGE=quay.io/redhat-user-workloads/acm-multicluster-glo-tenant/multicluster-global-hub-operator-globalhub-1-7@sha256:9dfc3f49ff193317c7a1443f05052f71c2eb834ece491152e0b018073712a9da
export MULTICLUSTER_GLOBAL_HUB_OPERATOR_IMAGE="registry.redhat.io/multicluster-globalhub/multicluster-globalhub-rhel9-operator@${MULTICLUSTER_GLOBAL_HUB_OPERATOR_STAGE_IMAGE##*@}"

export MULTICLUSTER_GLOBAL_HUB_GRAFANA_STAGE_IMAGE=quay.io/redhat-user-workloads/acm-multicluster-glo-tenant/glo-grafana-globalhub-1-7@sha256:bb2c896277e2bc0aa123491ba1fec3c1bf115a064165235a6dc2f01ab7cdc841
export MULTICLUSTER_GLOBAL_HUB_GRAFANA_IMAGE="registry.redhat.io/multicluster-globalhub/multicluster-globalhub-grafana-rhel9@${MULTICLUSTER_GLOBAL_HUB_GRAFANA_STAGE_IMAGE##*@}"

export MULTICLUSTER_GLOBAL_HUB_POSTGRES_EXPORTER_STAGE_IMAGE=quay.io/redhat-user-workloads/acm-multicluster-glo-tenant/postgres-exporter-globalhub-1-7@sha256:a48306b39461be0443d649a9ec2cd19632590848025d5dd34f9b2ea6e8a5ed2c
export MULTICLUSTER_GLOBAL_HUB_POSTGRES_EXPORTER_IMAGE="registry.redhat.io/multicluster-globalhub/multicluster-globalhub-postgres-exporter-rhel9@${MULTICLUSTER_GLOBAL_HUB_POSTGRES_EXPORTER_STAGE_IMAGE##*@}"

export MULTICLUSTER_GLOBAL_HUB_POSTGRESQL_IMAGE=registry.redhat.io/rhel9/postgresql-16@sha256:45c852b2cdd5ee802967cccc18c50dfaec35e080afe5d496c8b1429aa4902b4e

export MULTICLUSTER_GLOBAL_HUB_KESSEL_INVENTORY_API_STAGE_IMAGE=quay.io/redhat-services-prod/project-kessel-tenant/kessel-inventory/inventory-api@sha256:c443e7494d7b1dd4bb24234cf265a3f0fb5e9c3c0e2edeb2f00285a2286ff24f

export MULTICLUSTER_GLOBAL_HUB_KESSEL_SPICEDB_OPERATOR_STAGE_IMAGE=quay.io/redhat-services-prod/project-kessel-tenant/kessel-relations/spicedb-operator@sha256:4c27d1b073a0e44e02f03526fcafc24b7a224a492a88553e11a8bfc23646c513

export MULTICLUSTER_GLOBAL_HUB_KESSEL_SPICEDB_STAGE_IMAGE=quay.io/redhat-services-prod/project-kessel-tenant/kessel-relations/spicedb@sha256:c9b50dbc28d9a0db2fd2001eb6e9ebfbca5bfcc35d5537bfc1a25601c5648a29

export MULTICLUSTER_GLOBAL_HUB_KESSEL_RELATIONS_API_STAGE_IMAGE=quay.io/redhat-services-prod/project-kessel-tenant/kessel-relations/relations-api@sha256:fff1d072580a65ee78a82a845eb256a669f67a0b0c1b810811c2a66e6c73b10d

csv_name="multicluster-global-hub-operator.clusterserviceversion.yaml"
csv_file="manifests/${csv_name}"
if [ ! -f $csv_file ]; then
   echo "CSV file not found, the version or name might have changed on us!"
   exit 5
fi

PLACEHOLDER_PREFIX="image-registry.openshift-image-registry.svc:5000/multicluster-global-hub/"

# ART rebase writes registry.redhat.io pullspecs and leaves them in place.
# A Konflux build of unrebased git still has either ART placeholders or the
# original quay tags. Translate only those, and only once.
if grep -q "${PLACEHOLDER_PREFIX}" "${csv_file}"; then
  sed -i \
    -e "s|${PLACEHOLDER_PREFIX}multicluster-globalhub-rhel9-operator:latest|${MULTICLUSTER_GLOBAL_HUB_OPERATOR_IMAGE}|g" \
    -e "s|${PLACEHOLDER_PREFIX}multicluster-globalhub-manager-rhel9:latest|${MULTICLUSTER_GLOBAL_HUB_MANAGER_IMAGE}|g" \
    -e "s|${PLACEHOLDER_PREFIX}multicluster-globalhub-agent-rhel9:latest|${MULTICLUSTER_GLOBAL_HUB_AGENT_IMAGE}|g" \
    -e "s|${PLACEHOLDER_PREFIX}multicluster-globalhub-grafana-rhel9:latest|${MULTICLUSTER_GLOBAL_HUB_GRAFANA_IMAGE}|g" \
    -e "s|${PLACEHOLDER_PREFIX}multicluster-globalhub-postgres-exporter-rhel9:latest|${MULTICLUSTER_GLOBAL_HUB_POSTGRES_EXPORTER_IMAGE}|g" \
    -e "s|${PLACEHOLDER_PREFIX}postgresql-16:latest|${MULTICLUSTER_GLOBAL_HUB_POSTGRESQL_IMAGE}|g" \
    "${csv_file}"
elif grep -q "quay.io/stolostron/multicluster-global-hub-operator:latest" "${csv_file}"; then
  sed -i \
    -e "s|quay.io/stolostron/multicluster-global-hub-operator:latest|${MULTICLUSTER_GLOBAL_HUB_OPERATOR_IMAGE}|g" \
    -e "s|quay.io/stolostron/multicluster-global-hub-manager:latest|${MULTICLUSTER_GLOBAL_HUB_MANAGER_IMAGE}|g" \
    -e "s|quay.io/stolostron/multicluster-global-hub-agent:latest|${MULTICLUSTER_GLOBAL_HUB_AGENT_IMAGE}|g" \
    -e "s|quay.io/stolostron/grafana:2.12.0-SNAPSHOT-2024-09-03-21-11-25|${MULTICLUSTER_GLOBAL_HUB_GRAFANA_IMAGE}|g" \
    -e "s|quay.io/prometheuscommunity/postgres-exporter:v0.15.0|${MULTICLUSTER_GLOBAL_HUB_POSTGRES_EXPORTER_IMAGE}|g" \
    -e "s|quay.io/stolostron/postgresql-16:9.5-1732622748|${MULTICLUSTER_GLOBAL_HUB_POSTGRESQL_IMAGE}|g" \
    "${csv_file}"
fi

# Do not append a second block when ART or a previous run already wrote one.
if ! grep -q '^  relatedImages:' "${csv_file}"; then
  echo -e "  relatedImages:\n" \
       " - name: multicluster-global-hub-manager\n" \
       "   image: ${MULTICLUSTER_GLOBAL_HUB_MANAGER_IMAGE}\n" \
       " - name: multicluster-global-hub-agent\n" \
       "   image: ${MULTICLUSTER_GLOBAL_HUB_AGENT_IMAGE}\n" \
       " - name: grafana\n" \
       "   image: ${MULTICLUSTER_GLOBAL_HUB_GRAFANA_IMAGE}\n" \
       " - name: postgres-exporter\n" \
       "   image: ${MULTICLUSTER_GLOBAL_HUB_POSTGRES_EXPORTER_IMAGE}\n" \
       " - name: postgresql\n" \
       "   image: ${MULTICLUSTER_GLOBAL_HUB_POSTGRESQL_IMAGE}\n" \
    >> "${csv_file}"
fi

sed -i -e "s|multicluster-global-hub-operator\\.v|multicluster-global-hub-operator-rh\\.v|g" "${csv_file}"
sed -i -e "s|1.7.0-dev|1.7.0|g" "${csv_file}"
sed -i -e "s|^  operators.operatorframework.io.bundle.package.v1: multicluster-global-hub-operator$|  operators.operatorframework.io.bundle.package.v1: multicluster-global-hub-operator-rh|" "metadata/annotations.yaml"
