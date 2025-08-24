# Description
建立一個高可用、可水平擴展的 MongoDB Cluster

# Shell script
* 產生 TLS 證書 (無備份)
```sh
./generate-tls-certificate.sh
```
* 產生 TLS 證書 (有備份)
```sh
./generate-tls-certificate.sh --force
```
* 取得 client.pem 證書主體 (DN)
```sh
# 屬性的順序(CN -> OU -> O -> L -> ST -> C)
openssl x509 -in tls/client.pem -noout -subject -nameopt RFC2253
```
### 啟動 MongoDB Cluster
```sh
./local-dev.sh
```