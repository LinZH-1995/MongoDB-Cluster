#!/usr/bin/env bash
set -euo pipefail
# 嚴格權限：新建檔預設 600
umask 077
# 讀 .env
BASE="."
ENV_FILE="$BASE/.env"
if [ -f "$ENV_FILE" ]; then
  # 匯入需要的變數（避免巨量 export）
  set -a
  source "$ENV_FILE"
  set +a
else
  echo "ERROR: $ENV_FILE not found" >&2
  exit 1
fi
# 目錄
TLSDIR="$BASE/tls"
mkdir -p "$TLSDIR"
# --------------- 檢查必要變數 ----------------
: "${MONGODB_CLUSTER_CLIENT_COUNTRY_NAME:?missing}"
: "${MONGODB_CLUSTER_CLIENT_PROVINCE_NAME:?missing}"
: "${MONGODB_CLUSTER_CLIENT_CITY:?missing}"
: "${MONGODB_CLUSTER_CLIENT_ORGANIZATION_NAME:?missing}"
: "${MONGODB_CLUSTER_CLIENT_ORGANIZATION_UNIT_NAME:?missing}"
: "${MONGODB_CLUSTER_CLIENT_COMMON_NAME:?missing}"       # e.g. client-cn
: "${MONGODB_CLUSTER_CLIENT_EMAIL_ADDRESS:?missing}"

# member/server 憑證若要產，建議準備下列（可多個，用逗號）：
MONGO_HOSTNAMES="${MONGODB_CLUSTER_MEMBER_HOSTNAMES:-mongodb-cluster-router01,mongodb-cluster-router02}"
MONGO_IPS="${MONGODB_CLUSTER_MEMBER_IPS:-}"

# --------------- OpenSSL 設定檔 ----------------
CA_CNF="$TLSDIR/ca.cnf"
CLIENT_CNF="$TLSDIR/client.cnf"
SERVER_CNF="$TLSDIR/server.cnf"

cat > "$CA_CNF" <<'EOF'
[ req ]
prompt = no
distinguished_name = dn
x509_extensions = v3_ca
default_md = sha256
[ dn ]
C  = __C__
ST = __ST__
L  = __L__
O  = __O__
OU = __OU__
CN = __CN__
emailAddress = __EMAIL__
[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = CA:true
keyUsage = critical, keyCertSign, cRLSign
EOF

# client cert（用於 mongo x509 client auth）
cat > "$CLIENT_CNF" <<'EOF'
[ req ]
prompt = no
distinguished_name = dn
req_extensions = req_ext
default_md = sha256
[ dn ]
C  = __C__
ST = __ST__
L  = __L__
O  = __O__
OU = __OU__
CN = __CN__
emailAddress = __EMAIL__
# [ v3_req ]
# basicConstraints = CA:false
# keyUsage = critical, digitalSignature, keyEncipherment
# extendedKeyUsage = clientAuth
# subjectKeyIdentifier = hash
# authorityKeyIdentifier = keyid,issuer

# 只給 CSR 用 ( 不能放 authorityKeyIdentifier 這個 extension 不能出現在 CSR（req 階段），必須在 簽發證書（x509） 的階段由 CA 加上 ) 
[ req_ext ]
basicConstraints = CA:false
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth

# 真正簽證書時用的 extensions ( 這裡才放 AKI/SKI )
[ cert_ext ]
basicConstraints = CA:false
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
EOF

# member/server cert（供 mongod/mongos）
cat > "$SERVER_CNF" <<'EOF'
[ req ]
prompt = no
distinguished_name = dn
req_extensions = req_ext
default_md = sha256
[ dn ]
C  = __C__
ST = __ST__
L  = __L__
O  = __O__
OU = __OU__
CN = __CN__
emailAddress = __EMAIL__
# CSR 用（ 可放 SAN )
[ req_ext ]
basicConstraints = CA:false
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth, clientAuth
subjectAltName = @alt_names

# 證書用 ( 加入 AKI/SKI )
[ cert_ext ]
basicConstraints = CA:false
keyUsage = critical, digitalSignature, keyEncipherment, keyAgreement
extendedKeyUsage = serverAuth, clientAuth
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
subjectAltName = @alt_names

# [ v3_req ]
# basicConstraints = CA:false
# keyUsage = critical, digitalSignature, keyEncipherment
# extendedKeyUsage = serverAuth, clientAuth
# subjectKeyIdentifier = hash
# authorityKeyIdentifier = keyid,issuer
# subjectAltName = @alt_names
[ alt_names ]
# 這些會在等下用 sed 按需覆蓋
EOF

# 用實際值替換 placeholder
for f in "$CA_CNF" "$CLIENT_CNF" "$SERVER_CNF"; do
  sed -i \
    -e "s/__C__/${MONGODB_CLUSTER_CLIENT_COUNTRY_NAME}/g" \
    -e "s/__ST__/${MONGODB_CLUSTER_CLIENT_PROVINCE_NAME}/g" \
    -e "s/__L__/${MONGODB_CLUSTER_CLIENT_CITY}/g" \
    -e "s/__O__/${MONGODB_CLUSTER_CLIENT_ORGANIZATION_NAME}/g" \
    -e "s/__OU__/${MONGODB_CLUSTER_CLIENT_ORGANIZATION_UNIT_NAME}/g" \
    -e "s/__CN__/${MONGODB_CLUSTER_CLIENT_COMMON_NAME}/g" \
    -e "s/__EMAIL__/${MONGODB_CLUSTER_CLIENT_EMAIL_ADDRESS}/g" \
    "$f"
done

# --------------- 產生 CA（若不存在） ----------------
CA_KEY="$TLSDIR/rootCA.key"
CA_CRT="$TLSDIR/rootCA.pem"
if [ ! -f "$CA_KEY" ] || [ ! -f "$CA_CRT" ]; then
  openssl genrsa -out "$CA_KEY" 4096
  openssl req -x509 -new -key "$CA_KEY" -days 1825 -out "$CA_CRT" -config "$CA_CNF" -extensions v3_ca
  echo "CA created at $CA_CRT"
else
  echo "CA exists, skip."
fi

# --------------- 產生 Client Cert（用於應用程式連線） ----------------
CLIENT_KEY="$TLSDIR/client.key"
CLIENT_CSR="$TLSDIR/client.csr"
CLIENT_CRT="$TLSDIR/client.crt"
CLIENT_PEM="$TLSDIR/client.pem"

if [ ! -f "$CLIENT_PEM" ]; then
  openssl genrsa -out "$CLIENT_KEY" 2048
  openssl req  -new -key "$CLIENT_KEY" -out "$CLIENT_CSR" -config "$CLIENT_CNF" -reqexts req_ext
  openssl x509 -req -in "$CLIENT_CSR" -CA "$CA_CRT" -CAkey "$CA_KEY" -CAcreateserial -out "$CLIENT_CRT" -days 825 -extfile "$CLIENT_CNF" -extensions cert_ext
  cat "$CLIENT_KEY" "$CLIENT_CRT" > "$CLIENT_PEM"
  echo "Client cert at $CLIENT_PEM"
else
  echo "Client PEM exists, skip."
fi

# ---------------（可選）產生 Server/Member Cert 給 mongod/mongos ----------------
# 設定 SAN（FQDN / IP）
SAN_TMP="$TLSDIR/server_san.cnf"
cp "$SERVER_CNF" "$SAN_TMP"

i=1
IFS=',' read -r -a HN_ARR <<< "$MONGO_HOSTNAMES"
for h in "${HN_ARR[@]}"; do
  [ -n "$h" ] && echo "DNS.$i = $h" >> "$SAN_TMP" && i=$((i+1))
done
IFS=',' read -r -a IP_ARR <<< "$MONGO_IPS"
for ip in "${IP_ARR[@]}"; do
  [ -n "$ip" ] && echo "IP.$i = $ip" >> "$SAN_TMP" && i=$((i+1))
done

SERVER_KEY="$TLSDIR/member.key"
SERVER_CSR="$TLSDIR/member.csr"
SERVER_CRT="$TLSDIR/member.crt"
SERVER_PEM="$TLSDIR/member.pem"

if [ ! -f "$SERVER_PEM" ]; then
  openssl genrsa -out "$SERVER_KEY" 2048
  openssl req -new -key "$SERVER_KEY" -out "$SERVER_CSR" -config "$SAN_TMP" -reqexts req_ext
  openssl x509 -req -in "$SERVER_CSR" -CA "$CA_CRT" -CAkey "$CA_KEY" -CAcreateserial -out "$SERVER_CRT" -days 825 -extfile "$SAN_TMP" -extensions cert_ext
  cat "$SERVER_KEY" "$SERVER_CRT" > "$SERVER_PEM"
  echo "Server/Member cert at $SERVER_PEM"
else
  echo "Member PEM exists, skip."
fi

# --------------- 拷貝：請勿散佈到各 microservice 目錄 ----------------
# 建議：統一掛載 $TLSDIR 到需要的容器（或 Docker secrets）。
echo "All certs in: $TLSDIR"

# ---------------- Cleanup (keep only what you actually use) ----------------
# 開關：
# CLEAN_INTERMEDIATE=true|false   -> 是否清掉中間檔（預設 true）
# PURGE_CA_KEY=true|false         -> 是否連 rootCA.key 也刪掉（預設 false；刪了就無法再簽新證書）
# PURGE_SERIAL=true|false         -> 是否刪掉 rootCA.srl（預設 false；刪了序號會重置）

CLEAN_INTERMEDIATE="${CLEAN_INTERMEDIATE:-true}"
PURGE_CA_KEY="${PURGE_CA_KEY:-false}"
PURGE_SERIAL="${PURGE_SERIAL:-false}"

# 是否啟用強制模式
FORCE_MODE=false
if [[ "${1:-}" == "--force" ]]; then
  FORCE_MODE=true
fi

if [ "$CLEAN_INTERMEDIATE" = "true" ]; then
  if [ "$FORCE_MODE" = true ]; then
    # 建立備份資料夾
    BACKUP_DIR="$TLSDIR"_backup_$(date +%Y%m%d_%H%M%S)
    mkdir -p "$BACKUP_DIR"
    cp -a "$TLSDIR"/. "$BACKUP_DIR"/
    echo "Backup of TLS dir created at: $BACKUP_DIR"
  fi

  # 先刪暫存/中間檔（安全）
  rm -f "$TLSDIR"/server_san.cnf 2>/dev/null || true
  rm -f "$TLSDIR"/*_public.key   2>/dev/null || true

  # 再用 find 保留必要檔案，其餘全部砍掉
  # 保留：
  #   - rootCA.pem（CA 憑證，容器需要）
  #   - client.pem / client-*.pem（客戶端）
  #   - member.pem / member-*.pem（叢集節點）
  #   - rootCA.key（CA 私鑰，預設保留，之後可再簽發）
  #   - rootCA.srl（序號檔，預設保留）
  find "$TLSDIR" -type f \
    ! -name 'rootCA.pem' \
    ! -name 'rootCA.key' \
    ! -name 'rootCA.srl' \
    ! -name 'client.pem' \
    ! -name 'client-*.pem' \
    ! -name 'member.pem' \
    ! -name 'member-*.pem' \
    -delete

  # 依需求再額外清掉 CA 私鑰/序號檔（高風險）
  if [ "$PURGE_CA_KEY" = "true" ]; then
    rm -f "$TLSDIR/rootCA.key"
    echo "WARNING: rootCA.key removed. You won't be able to issue new certs with this CA."
  fi

  if [ "$PURGE_SERIAL" = "true" ]; then
    rm -f "$TLSDIR/rootCA.srl"
    echo "NOTE: rootCA.srl removed. Next issuance will reset certificate serial numbering."
  fi

  echo "Cleanup done. Kept: rootCA.pem, client*.pem, member*.pem$( [ "$PURGE_CA_KEY" = "false" ] && echo ', rootCA.key' ),$( [ "$PURGE_SERIAL" = "false" ] && echo ' rootCA.srl' )."
fi
