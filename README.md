# Multi-Site Highly Available Kubernetes Platform

A small multi-site network and Kubernetes platform that is built and rebuilt entirely from code.

## Architecture

    Site A (10.10.1.0/24)              Site B (10.10.2.0/24)
    kind cluster "site-a"              kind cluster "site-b"
    1 control-plane + 2 workers        1 control-plane + 1 worker
            |                                  |
            +---------- router container ------+
                  (10.10.1.254 / 10.10.2.254)

- Each site is its own Docker network with its own subnet.
- A Linux router container with IP forwarding connects the two sites.
- Nodes in each site have a static route to the other site through the router.
- Site A runs a sample app (`traefik/whoami`) with 3 replicas spread across the workers.

## Requirements

Ubuntu (or WSL2 Ubuntu), Docker, kind, kubectl.

## Usage

    make up        # build the network, both clusters and deploy the app
    make down      # remove everything
    make rebuild   # destroy and rebuild everything from code

## Verify the multi-site network

    IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' site-b-control-plane)
    docker exec site-a-worker curl -sk https://$IP:6443/version

## High availability demo

    NODE_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' site-a-worker2)
    docker stop site-a-worker
    for i in $(seq 1 60); do curl -s -m 2 http://$NODE_IP:30080 | grep Hostname || echo FAILED; sleep 1; done

The app keeps answering from the remaining pods. A few requests may fail for about 40 seconds
until Kubernetes detects the dead node. Kubernetes then recreates the lost replica on the healthy node.

    docker start site-a-worker    # bring the node back

## Notes

- Docker needs `"allow-direct-routing": true` in /etc/docker/daemon.json so traffic can be routed between the sites.
- inotify limits are raised in scripts/up.sh so several kind clusters can run together.

## Project layout

    clusters/   kind cluster definitions (site-a, site-b)
    scripts/    network, up and down scripts
    k8s/        Kubernetes manifests
    Makefile    make up / down / rebuild
