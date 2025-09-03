#!/usr/bin/env bash
set -euo pipefail

# === Привязки для конфигураторов кластера (cluster-scope) ===
kubectl apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: pd-cluster-configurers-binding
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: pd-cluster-configurer
subjects:
- kind: Group
  name: platform-configurers
YAML

# === Доменные неймспейсы: sales, utilities, finance, data ===

# Разработчики → полный доступ к прикладным ресурсам (без кластерных прав)
for ns in sales utilities finance data; do
  cat <<YAML | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pd-namespace-developers-binding
  namespace: ${ns}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: pd-namespace-developer
subjects:
- kind: Group
  name: ${ns}-developers
YAML
done

# Операционные менеджеры → базовый просмотр (встроенный view)
for ns in sales utilities finance data; do
  cat <<YAML | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: view-binding
  namespace: ${ns}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: view
subjects:
- kind: Group
  name: ${ns}-ops
YAML
done

# ИБ/аудит → привилегированный просмотр, включая секреты (namespace-scoped)
for ns in sales utilities finance data; do
  cat <<YAML | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: privileged-read-binding
  namespace: ${ns}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: pd-privileged-read
subjects:
- kind: Group
  name: secops
YAML
done

# По необходимости: лиды в отдельных NS → admin
for ns in sales utilities; do
  cat <<YAML | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ns-admins-binding
  namespace: ${ns}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
subjects:
- kind: Group
  name: ${ns}-leads
YAML
done
