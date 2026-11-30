#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
sudo sysctl -q fs.inotify.max_user_watches=524288 fs.inotify.max_user_instances=512
./scripts/network.sh
KIND_EXPERIMENTAL_DOCKER_NETWORK=site-a-net kind create cluster --config clusters/site-a.yaml
KIND_EXPERIMENTAL_DOCKER_NETWORK=site-b-net kind create cluster --config clusters/site-b.yaml
for n in $(kind get nodes --name site-a); do docker exec $n ip route add 10.10.2.0/24 via 10.10.1.254; done
for n in $(kind get nodes --name site-b); do docker exec $n ip route add 10.10.1.0/24 via 10.10.2.254; done
kubectl apply -f k8s/whoami.yaml --context kind-site-a
echo "Platform ready"
