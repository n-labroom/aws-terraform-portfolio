#!/bin/bash
#nginxのインストール
dnf install -y nginx

#nginxの自動起動設定・起動
systemctl enable nginx
systemctl start nginx

#テストページを作成
echo $(hostname) > /usr/share/nginx/html/index.html

#RDSへの接続確認用のMySQLクライアントのインストール
dnf install -y mariadb105

