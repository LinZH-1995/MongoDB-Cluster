#!/usr/bin/env bash
mongosh --host localhost --tls --tlsCertificateKeyFile /tls/client.pem --tlsCAFile /tls/rootCA.pem --authenticationDatabase '$external' --authenticationMechanism MONGODB-X509 <<EOF
db.getSiblingDB('$external').runCommand(
  {
    createUser: 'CN=myName,OU=myOrgUnit,O=myOrg,L=myLocality,ST=myState,C=myCountry',
    roles: [
         { role: 'readWrite', db: 'testdb' },
         { role: 'userAdminAnyDatabase', db: 'admin' }
    ],
    writeConcern: { w: 'majority', wtimeout: 5000 }
  }
)
exit;
EOF
