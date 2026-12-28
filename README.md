# TerraformによるAWSインフラ構築

## 目的

以前手動で構築したAWS環境をTerraformでコード化し、IaCによるインフラ構築への理解を深める

また、前回の課題を踏まえ、NAT Gatewayの冗長化とRDSのマルチAZ化を行い、可用性を高めた構成の構築・検証を行う

※ AWSマネジメントコンソールによる構築記録は[こちら](https://github.com/n-labroom/portfolio)

<br>

> [!NOTE]
> 本リポジトリは個人学習を目的とした構築・検証の記録であり、本番環境での動作や安全性を保証するものではありません

<br><br>

## 前回構成からの改善点

| 項目 | 改善前 | 改善後 | 改善理由 |
| --- | --- | --- | --- |
| インフラ構築 | 手動構築 | Terraform | 構築の自動化・再現性の向上 |
| NAT Gateway | 1台 | 各AZに1台（計2台） | 単一障害点の削減 |
| Amazon RDS | Single-AZ | Multi-AZ | 可用性の向上 |

<br><br>

## 構成図
<img src="images/architecture.png" alt="AWS構成図" width="600">
<br><br>

## 使用技術

| 項目 | 使用技術 | バージョン |
| --- | --- | --- |
| クラウド | AWS | - |
| IaC | Terraform | 1.17.2 |
| プロバイダー | AWS Provider | 6.74.0 |
| CLI | AWS CLI | 2.42.4 |
| バージョン管理 | Git | 2.55.0.windows.5 |
| リポジトリ管理 | GitHub | - |
| OS | Amazon Linux | 2023 |
| Webサーバー | Nginx | バージョン指定なし |
| データベース | MySQL（Amazon RDS） | 8.4.13 |

<br><br>

## ファイル構成

```text
aws-terraform-portfolio/
├── .gitignore             # Gitの管理対象外ファイルの設定
├── .terraform.lock.hcl    # プロバイダーのバージョン管理
├── README.md              # ポートフォリオの説明
├── main.tf                # Terraformの基本設定
├── variables.tf           # 変数定義
├── network.tf             # VPC・サブネット・ルーティング
├── security_groups.tf     # セキュリティグループ
├── iam.tf                 # IAM関連
├── ec2.tf                 # EC2関連
├── user_data.sh           # EC2の初期設定
├── alb.tf                 # ALB関連
├── rds.tf                 # RDS関連
├── certificate.tf         # ACM証明書関連
├── dns.tf                 # Route 53のDNS設定
└── images/　　　　　　     # 構成図・動作確認・検証結果の画像
```

<br><br>

## 構築手順

### 1. 事前準備

- AWS CLI・Terraform・VS Codeの準備
- IAMユーザーの作成とアクセスキーの発行（コンソール画面で）
- AWS CLIの認証設定
- Terraform State管理用のS3バケットの作成（コンソール画面で）
- Route 53ホストゾーン（今回は既存のものを再利用）

<br>

### 2. Terraformの初期化

AWS Providerの取得とS3バックエンドの初期化を実施した

```bash
terraform init
```

<br>

### 3. 設定ファイルの整形・検証

```bash
terraform fmt
terraform validate
```
<br>

### 4. 構築計画の確認

作成・変更・削除されるリソースを確認した

```bash
terraform plan
```

![terraform planの実行結果](./images/terraform-plan.png)

<br>

### 5. AWS環境の構築

構築計画を確認したうえで、AWSリソースの構築を実行した

```bash
terraform apply
```

初回構築時にはエラーが発生したが、設定を修正し、予定していた43個のリソースをすべて構築した

その後、改めて環境を構築し、43個のリソースが正常に作成されることを確認した

![terraform applyの実行結果（再構築時）](./images/terraform-apply.png)

※ エラーの詳細と対応については、後述の「発生した問題と対応」に記載

<br><br>

## 動作確認

### 1. NAT Gatewayの通信確認

各AZのEC2にSSM接続し、以下のコマンドを実行した

```bash
curl https://checkip.amazonaws.com
```

取得したIPアドレスは、それぞれ同一AZのNAT Gatewayに割り当てられたElastic IPと一致しており、設計どおりの経路で外部通信できることを確認した

**補足：SSM接続に必要な条件**

- SSM Agentがインストールされ、稼働していること（Amazon Linux 2023の公式AMIには標準搭載）
- SSM接続に必要なIAMロールの付与（AWS管理ポリシー `AmazonSSMManagedInstanceCore` を使用）
- Systems ManagerへのHTTPS通信経路が確保されていること（今回はNAT Gatewayを利用）

<br>

### 2. Nginxの起動確認

各EC2にSSM接続し、Nginxの稼働状態を確認した

```bash
systemctl status nginx
```

2台とも `Active: active (running)` と表示され、Nginxが正常に稼働していることを確認した

<br>

### 3. ALBのヘルスチェック確認

AWSマネジメントコンソールからターゲットグループの状態を確認した

各AZに配置した2台のEC2が `Healthy` となっており、ALBのヘルスチェックが正常に通過していることを確認しら

![ALBのヘルスチェック結果](./images/alb-health-check.png)

<br>

### 4. ALB経由のHTTPSアクセス・負荷分散の確認

ACMで発行したSSL/TLS証明書をALBに設定し、Route 53で設定した独自ドメインを使用してHTTPSでアクセスできることを確認した

また、アクセス先のEC2を識別できるよう、User Dataを使用してホスト名を表示するテストページを作成した

ブラウザから複数回アクセスし、各AZに配置した2台のEC2へリクエストが振り分けられていることを確認した

**ap-northeast-1a**

![EC2 1aへのアクセス結果](./images/alb-1a.png)

**ap-northeast-1c**

![EC2 1cへのアクセス結果](./images/alb-1c.png)

<br>

### 5. RDSへの接続確認

EC2にSSM接続し、MySQLクライアントを使用してRDSに接続した

```bash
mysql -h <RDSエンドポイント> -u admin -p
```

ログイン後、以下のSQLを実行し、データベースの一覧を取得した

```sql
SHOW DATABASES;
```

![RDSへの接続・SQL実行結果](./images/rds-databases.png)

作成したデータベース `terraformdb` が表示され、EC2からRDSへの接続およびSQLの実行が正常に行えることを確認した

<br>

### 6. RDSのフェイルオーバー検証

マルチAZ構成において、フェイルオーバー後の再接続とデータの保持を確認した

#### 6-1. テストデータの作成

EC2からRDSに接続し、検証用のデータベースとテーブルを作成して、テストデータを登録した

```sql
CREATE DATABASE failover_test;
USE failover_test;

CREATE TABLE test_data (
    id INT PRIMARY KEY,
    message VARCHAR(100)
);

INSERT INTO test_data (id, message)
VALUES (1, 'Failover test');

SELECT * FROM test_data;
```

![フェイルオーバー前のデータ](./images/rds-before-failover.png)

<br>

#### 6-2. フェイルオーバーの実行と確認

AWSマネジメントコンソールから、フェイルオーバーを伴うRDSの再起動を実行した

切り替え中は一時的に接続が切断されたが、約1分30秒でRDSが利用可能な状態に戻った

その後、SQLを再度実行し、同一エンドポイントでの再接続とテストデータが保持されていることを確認した

![フェイルオーバー時の接続断・再接続結果](./images/rds-after-failover.png)
#### 検証結果

| 確認項目 | 結果 |
|---|---|
| プライマリのAZ | ap-northeast-1c → ap-northeast-1a |
| 切り替え中の接続断 | 確認済み |
| 利用可能になるまでの時間 | 約1分30秒 |
| 同一エンドポイントでの再接続 | 成功 |
| テストデータの保持 | 確認済み |

※ 構成図のRDSのプライマリ・スタンバイの配置は一例であり、固定ではない

<br><br>

## リソースの削除

動作確認終了後、不要なAWS利用料金の発生を防ぐため、Terraformで構築したリソースを削除した

```bash
terraform destroy
```

構築した43個のリソースが正常に削除されたことを確認した

![リソースの削除結果](./images/terraform-destroy.png)

AWSマネジメントコンソールでも、EC2・RDS・NAT Gateway・ALBなど、リソースが削除されていることを目視で確認した

<br><br>

## 発生した問題と対応

### User DataによるNginxのインストール失敗

**事象**

EC2にSSM接続し、Nginxの稼働状態を確認したところ、以下のエラーが表示された

```text
Unit nginx.service could not be found.
```

cloud-init（EC2起動時の初期設定を実行する仕組み）のログを確認し、User Dataの実行に失敗していることを特定した

```text
Failed to run module scripts-user
```

**原因**

ルートテーブルの設定に記述ミスがあり、外部通信経路が確保される前にEC2が起動したため、Nginxのインストールに失敗したと考えられる

**対応**

ルートテーブルの設定を修正し、terraform applyを実行した

しかし、User DataはデフォルトではEC2の初回起動時にのみ実行されるため、通信経路を修正しただけではNginxはインストールされなかった

そのため、対象のEC2を再作成してUser Dataを再実行し、Nginxが正常に起動することを確認した

```bash
terraform plan -replace="aws_instance.ec2_a"
terraform apply -replace="aws_instance.ec2_a"
```

再作成後、Nginxが正常に起動していることを確認した

<br><br>

## 今回の学び

- 手動構築とIaCの両方を経験することで、リソースの設定方法や依存関係への理解が深まった
- 環境の再構築を通じて、インフラをコード化するメリットを実感した
- NAT Gatewayの冗長化とRDSのフェイルオーバー検証を通じて、可用性を考慮した設計や動作への理解が深まった
- 公式ドキュメントや類似事例を参照し、必要な設定やエラーの解決方法を調査することの重要性を学んだ

<br><br>

## 今後の課題

- depends_onを活用したリソース間の依存関係の明示と構築順序の見直しを行う
- 変数の活用範囲を広げ、モジュール化によって管理や再利用がしやすいコードに改善する
- コンテナやサーバーレス、監視サービスなど、これまで使用したことのないAWSサービスを組み合わせた構築・検証する

<br><br>

## 参考資料

Terraformでの構築やエラー対応にあたり、以下の資料を参考にした

### 公式ドキュメント

- [Terraform Registry - AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS公式 - MySQL コマンドラインクライアントのインストール](https://docs.aws.amazon.com/ja_jp/AmazonRDS/latest/UserGuide/mysql-install-cli.html)

### 技術記事

- [Terraform で構築する AWS Web3層構成（ALB + EC2 + RDS）実践](https://qiita.com/aiota/items/ab2f99ade4aadf358473)
- [Terraformで作るAWSシステムパターン② Web3層構成](https://qiita.com/kuraboshi/items/c33d063f2ab78d663901)
- [個人的備忘録：Terraform / CloudFormation の depends_on の使い方と注意点を整理してみた](https://qiita.com/free-honda/items/3aa8465ee980ad753e32)
- [Stack Overflow：TerraformによるEC2のUser Data実行失敗事例](https://stackoverflow.com/questions/69109047/user-data-is-not-executed-in-ec2-with-error-in-cloud-init-thru-terraform)
