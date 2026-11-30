up:
	kind create cluster --config clusters/site-a.yaml

down:
	kind delete cluster --name site-a

rebuild: down up
