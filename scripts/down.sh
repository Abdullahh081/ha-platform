#!/usr/bin/env bash
kind delete cluster --name site-a || true
kind delete cluster --name site-b || true
docker rm -f router host-a host-b || true
docker network rm site-a-net site-b-net || true
