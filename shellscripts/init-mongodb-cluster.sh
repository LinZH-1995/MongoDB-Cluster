docker exec mongodb-cluster-config-server01 ./shellscripts/init-config-server.sh
docker exec mongodb-cluster-shard01-a ./shellscripts/init-shard01.sh
docker exec mongodb-cluster-shard02-a ./shellscripts/init-shard02.sh
docker exec mongodb-cluster-shard03-a ./shellscripts/init-shard03.sh

sleep 15

docker exec mongodb-cluster-router01 ./shellscripts/init-router.sh
