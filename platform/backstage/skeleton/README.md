# ${{ values.name }}

${{ values.description }}

## Run tests

```sh
cd service
python -m unittest discover -s tests -v
```

The service is built into a container by GitHub Actions. Its Kubernetes
manifests are in `service/k8s/base`.
