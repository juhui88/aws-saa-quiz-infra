# aws-saa-quiz-infra

[aws-saa-quiz](https://github.com/juhui88/aws-saa-quiz) 정적 사이트를 S3 + CloudFront로 호스팅하는 Terraform 코드.

```
GitHub Actions (OIDC) ──▶ S3 (비공개) ◀── OAC ── CloudFront ──▶ https://xxxx.cloudfront.net
                                                   └─ CloudFront Function: /all/ → /all/index.html
```

## 구성

| 파일 | 내용 |
| --- | --- |
| `bootstrap/` | Terraform state 저장용 S3 버킷 (한 번만 실행, 로컬 state) |
| `s3.tf` | 사이트 버킷. 퍼블릭 접근 차단, CloudFront 배포에서 온 요청만 `GetObject` 허용 |
| `cloudfront.tf` | OAC, 배포, index.html 리라이트 함수, 403/404 → `/404.html` |
| `github_oidc.tf` | GitHub OIDC provider + 배포 역할 (앱 레포 `main` 브랜치만 assume, 업로드·무효화 권한만) |
| `github.tf` | 앱 레포의 Actions 변수 4개 자동 등록 |

State는 S3 backend에 저장되고, 잠금은 S3 네이티브 잠금(`use_lockfile`, Terraform 1.10+)을 씁니다. DynamoDB 테이블이 필요 없어요.

## 처음 한 번

```bash
# 0. 준비
aws sts get-caller-identity             # AWS 자격 증명 확인
export GITHUB_TOKEN=$(gh auth token)    # github provider 용

# 1. state 버킷 만들기
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
terraform -chdir=bootstrap output -raw backend_hcl > backend.hcl

# 2. 사이트 인프라 만들기
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
terraform output site_url
```

`apply`가 끝나면 앱 레포의 Actions 변수가 등록돼 있으므로, 앱 레포에서 `main`에 push하거나 deploy 워크플로를 수동 실행하면 사이트가 올라갑니다.

계정에 GitHub OIDC provider가 이미 있으면 `-var create_github_oidc_provider=false`를 붙이세요.

## 비용

개인 학습용 트래픽이면 거의 0원입니다. CloudFront 무료 티어(월 1TB 전송, 1천만 요청)와 수 MB짜리 S3 저장 용량 수준이에요. 정확한 무료 범위는 계정의 Billing 콘솔에서 확인하세요.

## 삭제

```bash
aws s3 rm s3://$(terraform output -raw bucket_name) --recursive
terraform destroy
```

state 버킷은 `prevent_destroy`로 보호돼 있습니다. 지우려면 `bootstrap/main.tf`에서 그 줄을 빼고 버킷을 비운 뒤 `terraform -chdir=bootstrap destroy`를 실행하세요.
