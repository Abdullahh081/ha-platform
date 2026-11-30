#!/usr/bin/env bash
set -e
# Two sites, each with its own subnet
docker network create --subnet 10.10.1.0/24 site-a-net || true
docker network create --subnet 10.10.2.0/24 site-b-net || true
# Router that connects both sites
docker run -d --name router --privileged --network site-a-net --ip 10.10.1.254 alpine sleep infinity
docker network connect --ip 10.10.2.254 site-b-net router
docker exec router sysctl -w net.ipv4.ip_forward=1
# One test host per site
docker run -d --name host-a --cap-add NET_ADMIN --network site-a-net --ip 10.10.1.10 alpine sleep infinity
docker run -d --name host-b --cap-add NET_ADMIN --network site-b-net --ip 10.10.2.10 alpine sleep infinity
docker exec host-a ip route add 10.10.2.0/24 via 10.10.1.254
docker exec host-b ip route add 10.10.1.0/24 via 10.10.2.254
echo "Network ready"
