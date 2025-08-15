#!/usr/bin/env bash
mongosh --host localhost --tls --tlsCertificateKeyFile /tls/client.pem --tlsCAFile /tls/rootCA.pem <<EOF
rs.initiate({
  _id: "rs-config-server",
  configsvr: true,
  version: 1,
  members: [
    {
      _id: 0,
      host: "mongodb-cluster-config-server01:27017"
    },
    {
      _id: 1,
      host: "mongodb-cluster-config-server02:27017"
    },
    {
      _id: 2,
      host: "mongodb-cluster-config-server03:27017"
    }
  ]
});
EOF