#!/usr/bin/env bash
mongosh --host localhost --tls --tlsCertificateKeyFile /tls/client.pem --tlsCAFile /tls/rootCA.pem <<EOF
rs.initiate({
  _id: "rs-shard-01",
  version: 1,
  members: [
    {
      _id: 0,
      host: "mongodb-cluster-shard01-a:27017"
    },
    {
      _id: 1,
      host: "mongodb-cluster-shard01-b:27017"
    },
    {
      _id: 2,
      host: "mongodb-cluster-shard01-c:27017"
    }
  ]
});
EOF
