| Роль                                   | Права роли                                                                                                                                                                                                                                                                                                                                                            | Группы пользователей                                                            |
| -------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| `pd-cluster-configurer` (ClusterRole)  | Управление объектами кластера на уровне control-plane (создание/изменение `namespaces`, `resourcequotas`, `limitranges`, `networkpolicies`, `storageclasses` (list/get), `priorityclasses` (list/get), `rbac.authorization.k8s.io/{roles,rolebindings}` в **любой** NS через ClusterRoleBinding на админскую группу); без доступа к `secrets` по умолчанию            | Платформенная/DevOps-команда (функциональные инженеры по эксплуатации и DevOps) |
| `pd-privileged-read` (ClusterRole)     | Привилегированный **просмотр**: `get/list/watch` для `secrets`, `configmaps`, `pods`, `pods/log`, `events`, `ingresses`, `deployments`, `statefulsets`, `jobs`, `cronjobs`. Без mutating-прав                                                                                                                                                                         | Специалист(ы) по ИБ, аудиторы, SRE-oncall                                       |
| `view` (встроенный ClusterRole)        | Базовый просмотр ресурсов неймспейса (без `secrets`)                                                                                                                                                                                                                                                                                                                  | Операционные менеджеры доменов (например, менеджеры «продаж», ЖКУ и пр.)        |
| `pd-namespace-developer` (ClusterRole) | Полный контроль над прикладными ресурсами **в рамках своего NS**: `create/get/list/watch/update/patch/delete` для `deployments`, `statefulsets`, `daemonsets`, `jobs`, `cronjobs`, `services`, `ingresses`, `configmaps`, `secrets`, `serviceaccounts`; `get/patch` `hpa`; доступ к `pods/log`, `events`; **без** прав на RBAC, `namespaces`, `clusterroles`, `nodes` | Функциональные команды разработки по доменам                                    |
| `pd-namespace-readonly` (ClusterRole)  | Расширенный просмотр (как `view`) + `pods/log`; **без** доступа к `secrets`                                                                                                                                                                                                                                                                                           | Бизнес-аналитики, наблюдатели, стажёры                                          |
| `admin` (встроенный ClusterRole)       | Администрирование в пределах NS (без доступа к кластерным ресурсам вне NS)                                                                                                                                                                                                                                                                                            | Лиды продуктовых команд по доменам, где требуется локальная «админка» NS        |

 
### Запуск и конфигурация
1. Инициализация Minikube:
    ```shell
    minikube start
    kubectl cluster-info
    ```
2. Создать пользователей:
    ```shell
    ./create_users.sh   
    ```
3. Создать NS и роли:
    ```shell
    ./create_roles.sh
    ```
4. Связать пользователей/группы с ролями:
    ```shell
    bind_users.sh
    ```