#!/bin/bash


sudo apt update 
sudo apt install -y docker.io



if sudo systemctl is-active --quiet docker; then 
	
	echo "docker service unactivated"

	sudo systemctl start docker

else

    echo "docker service is running and active"

	docker run hello-world

	docker ps >> dockerOutput.txt

fi	
