# k8s-sso-demo

A web app with two images (nginx frontend, `traefik/whoami` backend) on a local minikube cluster. Terraform creates the cluster and installs ingress-nginx and Argo CD. A custom Helm chart deploys the app behind a GitHub login, using oauth2-proxy and two ingresses.

Tested on macOS (Apple Silicon) with Colima, Kubernetes v1.35.8 and Helm 4.

Requirements: a Docker runtime with 4 CPUs and 6 GB of free memory, `minikube`, `kubectl`, `helm`, `terraform` 1.5 or newer, and a GitHub account.

## Run it

```bash
git clone https://github.com/sidhie/k8s-sso-demo.git
cd k8s-sso-demo
```

**1. Create the cluster** (about three minutes, kubectl context `challenge`):

```bash
terraform -chdir=terraform init
terraform -chdir=terraform apply
```

**2. Forward the ingress port** and leave this running in a second terminal:

```bash
kubectl -n ingress-nginx port-forward svc/ingress-nginx-controller 8080:80
```

**3. Deploy the app with GitHub login.** Register a GitHub OAuth app with the callback URL `http://app.127.0.0.1.nip.io:8080/oauth2/callback`, then fill in its credentials and your username:

```bash
kubectl create namespace webapp
kubectl -n webapp create secret generic oauth2-proxy-credentials \
  --from-literal=client-id=YOUR_CLIENT_ID \
  --from-literal=client-secret=YOUR_CLIENT_SECRET \
  --from-literal=cookie-secret="$(openssl rand -base64 32 | tr -- '+/' '-_')"
helm upgrade --install webapp charts/webapp -n webapp --wait \
  -f environments/example/values.yaml \
  --set 'oauth2proxy.githubUsers={YOUR_GITHUB_USERNAME}'
helm test webapp -n webapp
```

Open `http://app.127.0.0.1.nip.io:8080` and sign in. `/api/` shows the user name that the backend receives.

**4. Deploy from Git with Argo CD.** For demonstration only, this deploys a second copy of the app, without login, in its own namespace `webapp-quickstart`. That way you can see Argo CD sync from Git without needing any keys. In a real setup, Argo CD would manage a single copy with login, as `argocd/application.yaml` does.

```bash
kubectl apply -f argocd/quickstart.yaml
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
```

Log in at `http://argocd.127.0.0.1.nip.io:8080` as `admin` with the printed password. The app runs at `http://quickstart.127.0.0.1.nip.io:8080`.

## Encrypted secrets and Argo CD SSO

- **Secrets:** `environments/dev/secrets.enc.yaml` is encrypted with SOPS and age. Argo CD decrypts it with helm-secrets when it deploys `argocd/application.yaml`. Only the maintainer's keys can decrypt it. To use your own, fork the repo, set your fork as `repoURL`, put your GitHub username in `environments/dev/values.yaml`, replace the keys in `.sops.yaml` and the encrypted file, and store your private key as `key.txt` in the Secret `helm-secrets-private-keys` in `argocd`.
- **Argo CD SSO:** GitHub login through Dex, off by default. To turn it on, create a second OAuth app (callback URL `http://argocd.127.0.0.1.nip.io:8080/api/dex/callback`) and the Secret `argocd-dex-github` in `argocd` with the keys `clientID` and `clientSecret` and the label `app.kubernetes.io/part-of=argocd`. Then set `argocd_sso_enabled = true` and `argocd_admin_email` in `terraform/terraform.tfvars` and apply again.

## Limitations

- Local setup only. For production, add TLS, an external secret store and remote Terraform state.
- ingress-nginx was retired in March 2026. It is used here because it works with oauth2-proxy out of the box, while external authentication in Gateway API is still experimental.
