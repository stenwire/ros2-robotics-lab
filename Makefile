CONTAINER := ros2_humble_gazebo_harmonic

.PHONY: help build up down shell gazebo logs clean fix-endings

help:
	@echo ""
	@echo "ROS2 Humble + Gazebo Harmonic - Available Commands"
	@echo "---------------------------------------------------"
	@echo "  make build         Build the Docker image"
	@echo "  make up            Start the container"
	@echo "  make down          Stop and remove the container"
	@echo "  make shell         Open a bash shell in the container"
	@echo "  make gazebo        Launch Gazebo GUI inside the container"
	@echo "  make logs          Tail container logs"
	@echo "  make clean         Remove container and image"
	@echo "  make fix-endings   Fix CRLF line endings in all .sh files (Windows)"
	@echo ""

build:
	docker-compose build

up:
	docker-compose up -d
	@echo "Container started. Run 'make shell' to enter it."

down:
	docker-compose down

shell:
	docker exec -it $(CONTAINER) bash

gazebo:
	docker exec -it $(CONTAINER) bash -c "source /opt/ros/humble/setup.bash && ign gazebo"

logs:
	docker logs -f $(CONTAINER)

clean:
	docker-compose down --rmi local --volumes --remove-orphans

fix-endings:
	@find ros2_humble_ws -name "*.sh" -exec sed -i 's/\r//' {} +
	@echo "Fixed line endings in all .sh files."
