
# # 取得環境變數
# # at /database or /
# if (test -d '../database') then
#   source ../.env
#   mkdir -p tls
# else
#   source ./.env
#   mkdir -p ./database/tls
# fi

# COUNTRY_NAME=${MONGODB_CLUSTER_CLIENT_COUNTRY_NAME}
# PROVINCE_NAME=${MONGODB_CLUSTER_CLIENT_PROVINCE_NAME}
# CITY=${MONGODB_CLUSTER_CLIENT_CITY}
# ORGANIZATION_NAME=${MONGODB_CLUSTER_CLIENT_ORGANIZATION_NAME}
# ORGANIZATION_UNIT_NAME=${MONGODB_CLUSTER_CLIENT_ORGANIZATION_UNIT_NAME}
# COMMON_NAME=${MONGODB_CLUSTER_CLIENT_COMMON_NAME}
# EMAIL_ADDRESS=${MONGODB_CLUSTER_CLIENT_EMAIL_ADDRESS}
# CHALLANGE_PASSWORD=${MONGODB_CLUSTER_CLIENT_CHALLANGE_PASSWORD}
# OPTIONAL_COMAPNY_NAME=${MONGODB_CLUSTER_CLIENT_OPTIONAL_COMAPNY_NAME}

# if (test -d '../database') then
#   openssl genrsa -out ./tls/rootCA.key 2048
#   openssl rsa -in ./tls/rootCA.key -pubout -out ./tls/rootCA_public.key
#   echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}" | openssl req -x509 -new -nodes -key ./tls/rootCA.key -sha256 -days 1024 -out ./tls/rootCA.pem

#   openssl genrsa -out ./tls/client.key 2048
#   openssl rsa -in ./tls/client.key -pubout -out ./tls/client_public.key
#   echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}\\n${CHALLANGE_PASSWORD}\\n${OPTIONAL_COMAPNY_NAME}" | openssl req -nodes -new -key ./tls/client.key -out ./tls/client.csr
#   echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}" | openssl x509 -req -extensions v3_ca -extfile ./tls-extensions-x509-client.cnf -in ./tls/client.csr -CA ./tls/rootCA.pem -CAkey ./tls/rootCA.key -CAcreateserial -out ./tls/client.crt -sha256 -days 1024
#   cat ./tls/client.key ./tls/client.crt > ./tls/client.pem

#   find ../ -type d -iregex ".+-microservice" -exec cp ./tls/rootCA.pem {}/rootCA.pem \;
#   find ../ -type d -iregex ".+-microservice" -exec cp ./tls/client.pem {}/client.pem \;
# else
#   openssl genrsa -out ./database/tls/rootCA.key 2048
#   openssl rsa -in ./database/tls/rootCA.key -pubout -out ./database/tls/rootCA_public.key
#   echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}" | openssl req -x509 -new -nodes -key ./database/tls/rootCA.key -sha256 -days 1024 -out ./database/tls/rootCA.pem

#   openssl genrsa -out ./database/tls/client.key 2048
#   openssl rsa -in ./database/tls/client.key -pubout -out ./database/tls/client_public.key
#   echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}\\n${CHALLANGE_PASSWORD}\\n${OPTIONAL_COMAPNY_NAME}" | openssl req -nodes -new -key ./database/tls/client.key -out ./database/tls/client.csr
#   echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}" | openssl x509 -req -extensions v3_ca -extfile ./database/tls-extensions-x509-client.cnf -in ./database/tls/client.csr -CA ./database/tls/rootCA.pem -CAkey ./database/tls/rootCA.key -CAcreateserial -out ./database/tls/client.crt -sha256 -days 1024
#   cat ./database/tls/client.key ./database/tls/client.crt > ./database/tls/client.pem

#   find ./ -type d -iregex ".+-microservice" -exec cp ./database/tls/rootCA.pem {}/rootCA.pem \;
#   find ./ -type d -iregex ".+-microservice" -exec cp ./database/tls/client.pem {}/client.pem \;
# fi

# COUNTRY_NAME=${MONGODB_CLUSTER_COUNTRY_NAME}
# PROVINCE_NAME=${MONGODB_CLUSTER_PROVINCE_NAME}
# CITY=${MONGODB_CLUSTER_CITY}
# ORGANIZATION_NAME=${MONGODB_CLUSTER_ORGANIZATION_NAME}
# ORGANIZATION_UNIT_NAME=${MONGODB_CLUSTER_ORGANIZATION_UNIT_NAME}
# COMMON_NAME=${MONGODB_CLUSTER_COMMON_NAME}
# EMAIL_ADDRESS=${MONGODB_CLUSTER_EMAIL_ADDRESS}
# CHALLANGE_PASSWORD=${MONGODB_CLUSTER_CHALLANGE_PASSWORD}
# OPTIONAL_COMAPNY_NAME=${MONGODB_CLUSTER_OPTIONAL_COMAPNY_NAME}

# openssl genrsa -out ./tls/member.key 2048
# openssl rsa -in ./tls/member.key -pubout -out ./tls/member_public.key
# echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}\\n${CHALLANGE_PASSWORD}\\n${OPTIONAL_COMAPNY_NAME}" | openssl req -nodes -new -key ./tls/member.key -out ./tls/member.csr
# echo -e "${COUNTRY_NAME}\\n${PROVINCE_NAME}\\n${CITY}\\n${ORGANIZATION_NAME}\\n${ORGANIZATION_UNIT_NAME}\\n${COMMON_NAME}\\n${EMAIL_ADDRESS}" | openssl x509 -req -extensions v3_ca -extfile ./tls-extensions-x509-member.cnf -in ./tls/member.csr -CA ./tls/rootCA.pem -CAkey ./tls/rootCA.key -CAcreateserial -out ./tls/member.crt -sha256
# cat ./tls/member.key ./tls/member.crt > ./tls/member.pem
