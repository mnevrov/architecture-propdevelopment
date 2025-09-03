# Task5 — Управление трафиком внутри кластера Kubertnetes

## 1) Запуск
Сетевые политики требуют CNI с поддержкой NetworkPolicy (Calico/Cilium):
```bash
minikube start --cni=calico
kubectl -n kube-system rollout status ds/calico-node
```

## 2) Разворачиваем сервисы и метки
```bash
kubectl create namespace app-space
kubectl -n app-space run front-end-app           --image=nginx --labels=role=front-end          --expose --port=80
kubectl -n app-space run back-end-api-app        --image=nginx --labels=role=back-end-api       --expose --port=80
kubectl -n app-space run admin-front-end-app     --image=nginx --labels=role=admin-front-end    --expose --port=80
kubectl -n app-space run admin-back-end-api-app  --image=nginx --labels=role=admin-back-end-api --expose --port=80
kubectl -n app-space run isolated-app            --image=nginx --labels=role=isolated-api       --expose --port=80
```

## 3) Применяем сетевые политики
```bash
kubectl apply -f non-admin-api-allow.yaml
kubectl -n app-space get netpol
```


