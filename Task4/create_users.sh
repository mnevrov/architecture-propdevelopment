#!/usr/bin/env bash
set -euo pipefail

# === Настройки ===
KCTX="${KCTX:-minikube}"                 # имя текущего контекста kubeconfig
KNS="${KNS:-default}"                    # дефолтный ns для контекстов пользователей
OUT_DIR="${OUT_DIR:-./users}"
mkdir -p "$OUT_DIR"

# Пути к CA Minikube
# Обычно: ~/.minikube/ca.crt и ~/.minikube/ca.key
CA_CRT="${CA_CRT:-$HOME/.minikube/ca.crt}"
CA_KEY="${CA_KEY:-$HOME/.minikube/ca.key}"

if [[ ! -f "$CA_CRT" || ! -f "$CA_KEY" ]]; then
  echo "CA files not found. Set CA_CRT and CA_KEY env vars. Abort."
  exit 1
fi

# Получаем параметры подключения текущего кластера
CLUSTER_NAME=$(kubectl config view -o jsonpath="{.contexts[?(@.name=='$KCTX')].context.cluster}")
SERVER_URL=$(kubectl config view -o jsonpath="{.clusters[?(@.name=='$CLUSTER_NAME')].cluster.server}")

echo "Using cluster: $CLUSTER_NAME ($SERVER_URL)"

create_user () {
  local USERNAME="$1"
  local GROUP="$2"     # Группа = O в сертификате

  local CN="$USERNAME"
  local O="$GROUP"
  local KEY="$OUT_DIR/${USERNAME}.key"
  local CSR="$OUT_DIR/${USERNAME}.csr"
  local CRT="$OUT_DIR/${USERNAME}.crt"
  local KCFG="$OUT_DIR/${USERNAME}.kubeconfig"

  # 1) Генерим ключ и CSR c CN и O (group)
  openssl genrsa -out "$KEY" 2048
  openssl req -new -key "$KEY" -out "$CSR" -subj "/CN=${CN}/O=${O}"

  # 2) Подписываем клиентский сертификат CA кластера
  openssl x509 -req -in "$CSR" -CA "$CA_CRT" -CAkey "$CA_KEY" -CAcreateserial \
    -out "$CRT" -days 365 -sha256

  # 3) Собираем отдельный kubeconfig для пользователя
  kubectl config --kubeconfig="$KCFG" set-cluster "$CLUSTER_NAME" \
    --server="$SERVER_URL" --certificate-authority="$CA_CRT" --embed-certs=true

  kubectl config --kubeconfig="$KCFG" set-credentials "$USERNAME" \
    --client-certificate="$CRT" --client-key="$KEY" --embed-certs=true

  kubectl config --kubeconfig="$KCFG" set-context "${USERNAME}@${CLUSTER_NAME}" \
    --cluster="$CLUSTER_NAME" --namespace="$KNS" --user="$USERNAME"

  kubectl config --kubeconfig="$KCFG" use-context "${USERNAME}@${CLUSTER_NAME}"

  echo "Created user $USERNAME (group: $GROUP) -> $KCFG"
}

# === Примеры пользователей ===
# 1) Разработчик домена продаж
create_user "alice" "sales-developers"

# 2) Специалист по ИБ (привилегированный просмотр)
create_user "bob" "secops"

# 3) Платформенный инженер (настройка кластера)
create_user "carol" "platform-configurers"
