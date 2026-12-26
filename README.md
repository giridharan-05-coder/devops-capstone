# DevOps Capstone - Python Hello App

Name: Giridharan D  
Register No: 231001044

## Q1. Jira

I planned the work in Jira before starting.

### 1. Created the project, epic and six stories in the backlog.

`q1-image1.png`

![Backlog](screenshots/screenshots/q1-image1.png)

### 2. Started Sprint 1. All stories are in To Do.

`q1-image2.png`

![Active board at the start](screenshots/screenshots/q1-image2.png)

### 3. Moved all the stories to Done.

`q1-image3.png`

![Board at the end](screenshots/screenshots/q1-image3.png)

## Q2. Docker basics

I tried the basic container commands using nginx.

### 1. Checked the Docker version and started checking system info.

```
docker --version
docker info
```

`q2-image1.png`

![Docker version](screenshots/screenshots/q2-image1.png)

### 2. Rest of the system info.

`q2-image2.png`

![Docker system information](screenshots/screenshots/q2-image2.png)

### 3. Ran nginx on port 8081, checked logs, went inside and inspected it.

```
docker run -d --name web-test -p 8081:80 nginx
docker ps
docker logs web-test
docker exec -it web-test bash
docker inspect web-test
```

`q2-image3.png`

![Run, logs and shell](screenshots/screenshots/q2-image3.png)

### 4. Opened http://localhost:8081 in the browser.

`q2-image4.png`

![nginx page on port 8081](screenshots/screenshots/q2-image4.png)

### 5. Got the IP, stopped, started and removed the container.

```
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web-test
docker stop web-test
docker ps -a
docker start web-test
docker ps
docker stop web-test
docker rm web-test
```

`q2-image5.png`

![IP address, stop, start and remove](screenshots/screenshots/q2-image5.png)

Image vs container: an image is like a template with the app and its requirements. A container is what we get when we run that image. We can run many containers from the same image.

## Q3. Docker pull

I pulled some images and compared them.

### 1. Pulled the slim and alpine images.

```
docker pull python:3.12-slim
docker pull nginx:alpine
```

`q3-image1.png`

![Pulling slim and alpine](screenshots/screenshots/q3-image1.png)

### 2. Pulled the full Python image and listed images.

```
docker pull python:3.12
docker images
```

`q3-image2.png`

![Pulling python:3.12](screenshots/screenshots/q3-image2.png)

### 3. Compared the sizes.

```
docker image ls python
```

`q3-image3.png`

![Size comparison](screenshots/screenshots/q3-image3.png)

### 4. Got the digest and pulled using it.

```
docker image inspect python:3.12-slim --format='{{index .RepoDigests 0}}'
docker pull python@sha256:df5f432ededef71dda688441d1e57f631b2427541ac6cce5cf65da41745d3f76
```

`q3-image4.png`

![Pull by digest](screenshots/screenshots/q3-image4.png)

Using latest in production is risky because it keeps changing. We may get a new version which we never tested, and it is hard to know which one was running before.

## Q4. Docker image

I made a Docker image for the Flask app.

### 1. Built v1 and ran it.

```
docker build -t hello-app:v1 .
docker run -d --name hello-v1 -p 5000:5000 hello-app:v1
```

`q4-image1.png`

![Build of v1](screenshots/screenshots/q4-image1.png)

### 2. Opened the v1 app on port 5000.

`q4-image2.png`

![v1 response](screenshots/screenshots/q4-image2.png)

### 3. Removed v1, built v2, ran it and checked the layers.

```
docker stop hello-v1
docker rm hello-v1
docker build -t hello-app:v2 .
docker run -d --name hello-v2 -p 5000:5000 hello-app:v2
docker history hello-app:v2
```

`q4-image3.png`

![Build of v2 with cached layers and history](screenshots/screenshots/q4-image3.png)

### 4. Opened the v2 app.

`q4-image4.png`

![v2 response](screenshots/screenshots/q4-image4.png)

In the v2 build only app.py was changed, so the other steps show CACHED.

## Q5. Docker volume

I checked whether data stays after removing a container.

### 1. Created the volume and inspected it.

```
docker volume create hello-data
docker volume ls
docker volume inspect hello-data
```

`q5-image1.png`

![Volume inspect](screenshots/screenshots/q5-image1.png)

### 2. Called the app 5 times, replaced the container and called again.

```
docker stop hello-v2
docker rm hello-v2
docker run -d --name hello-volume -p 5000:5000 -v hello-data:/data hello-app:v2
curl http://localhost:5000
docker stop hello-volume
docker rm hello-volume
docker run -d --name hello-volume-new -p 5000:5000 -v hello-data:/data hello-app:v2
curl http://localhost:5000
```

`q5-image2.png`

![Counts before and after](screenshots/screenshots/q5-image2.png)

### 3. Created a file on my laptop and read it inside the container.

```
echo "Hello from Ubuntu Host" > host-file.txt
docker run --rm -it -v "$(pwd):/app" python:3.12-slim bash
cat /app/host-file.txt
```

`q5-image3.png`

![Bind mount](screenshots/screenshots/q5-image3.png)

Named volume is managed by Docker, so it is good for saving app data. Bind mount uses a folder from our system, so it is useful while developing because changes show directly.

## Q6. Docker network

I checked how containers talk to each other.

### 1. Created the network.

```
docker network create hello-net
docker network ls
```

`q6-image1.png`

![Network created](screenshots/screenshots/q6-image1.png)

### 2. Ran web1 and web2, called web1 by name and inspected the network.

```
docker run -d --name web1 --network hello-net hello-app:v2
docker run -d --name web2 --network hello-net hello-app:v2
docker exec web2 python -c "import urllib.request; print(urllib.request.urlopen('http://web1:5000').read().decode())"
docker network inspect hello-net
```

`q6-image2.png`

![Successful call and IP addresses](screenshots/screenshots/q6-image2.png)

### 3. Tried the same on the default bridge and it failed.

```
docker rm -f web1 web2
docker run -d --name web1 --network bridge hello-app:v2
docker run -d --name web2 --network bridge hello-app:v2
docker exec web2 python -c "import urllib.request; print(urllib.request.urlopen('http://web1:5000').read().decode())"
```

`q6-image3.png`

![Failed call on the default bridge](screenshots/screenshots/q6-image3.png)

It failed on the default bridge because it does not have DNS for container names. A network which we create has it, so web1 can be found.

## Q7. Docker compose

I ran both containers together using Compose.

### 1. Started the stack and checked status.

```
docker compose up -d --build
docker compose ps
```

`q7-image1.png`

![Stack started and status](screenshots/screenshots/q7-image1.png)

### 2. Checked the logs.

```
docker compose logs
```

`q7-image2.png`

![Logs](screenshots/screenshots/q7-image2.png)

### 3. Called both services and checked the volume.

```
curl http://localhost:5000
curl http://localhost:5003
docker volume inspect devops-capstone_hello-data
docker volume ls
```

`q7-image3.png`

![Responses and shared volume](screenshots/screenshots/q7-image3.png)

web2 waits till web1 is healthy and only then it starts.

## Q8. Kubernetes (minikube)

I set up a local cluster with minikube.

### 1. Started minikube, checked the cluster and created the namespace.

```
minikube version
minikube start --driver=docker
kubectl cluster-info
kubectl get nodes
kubectl get pods -n kube-system
kubectl create namespace capstone
kubectl get namespace
```

`q8-image1.png`

![Cluster setup](screenshots/screenshots/q8-image1.png)

### 2. Loaded the image into minikube.

```
minikube image load hello-app:v2
minikube image ls
```

`q8-image2.png`

![Image loaded](screenshots/screenshots/q8-image2.png)

- API server: receives all the requests to the cluster.
- Scheduler: decides which node a pod should run on.
- etcd: saves all the cluster data.
- kubelet: runs on the node and makes sure the containers are running.

## Q9. Kubernetes containers

I deployed the app on Kubernetes.

### 1. Applied the deployment and service.

```
kubectl apply -f deployment.yaml
kubectl get pods -n capstone
kubectl apply -f service.yaml
kubectl get services -n capstone
minikube service hello-service -n capstone
```

`q9-image1.png`

![Deployment and service](screenshots/screenshots/q9-image1.png)

### 2. App opened in the browser.

`q9-image2.png`

![App response](screenshots/screenshots/q9-image2.png)

### 3. Scaled to 4 replicas.

```
kubectl scale deployment hello-app --replicas=4 -n capstone
kubectl get pods -n capstone
```

`q9-image3.png`

![Scaled to four](screenshots/screenshots/q9-image3.png)

### 4. Deleted a pod, updated to v3 and rolled back.

```
kubectl delete pod hello-app-7f7bd846b5-4hptf -n capstone
kubectl get pods -n capstone
docker tag hello-app:v2 hello-app:v3
minikube image load hello-app:v3
kubectl set image deployment/hello-app hello-app=hello-app:v3 -n capstone
kubectl rollout status deployment/hello-app -n capstone
kubectl rollout history deployment/hello-app -n capstone
kubectl rollout undo deployment/hello-app -n capstone
```

`q9-image4.png`

![Pod replacement, update and rollback](screenshots/screenshots/q9-image4.png)

### 5. Checked the pods after rollback.

```
kubectl describe deployment hello-app -n capstone
kubectl rollout status deployment/hello-app -n capstone
kubectl get pods -n capstone
```

`q9-image5.png`

![Pods after rollback](screenshots/screenshots/q9-image5.png)

Note: the probes call / so the visit count goes up even if we don't open the page. The deployment.yaml in the repo has 1 replica because I changed it for Q10.

## Q10. Kubernetes volume

I made the visit count stay even if the pod is deleted.

### 1. Created the PVC.

```
kubectl apply -f pvc.yaml
kubectl get pvc -n capstone
```

`q10-image1.png`

![PVC bound](screenshots/screenshots/q10-image1.png)

### 2. Created the ConfigMap.

```
kubectl get configmap -n capstone
kubectl create configmap app-config --from-file=config.txt -n capstone
```

`q10-image2.png`

![ConfigMap created](screenshots/screenshots/q10-image2.png)

### 3. Scaled to 1 replica.

```
kubectl scale deployment hello-app --replicas=1 -n capstone
kubectl get pods -n capstone
minikube service hello-service -n capstone --url
```

`q10-image3.png`

![One replica](screenshots/screenshots/q10-image3.png)

### 4. Read the config file, called the app and deleted the pod.

```
kubectl exec -n capstone deploy/hello-app -- cat /config/config.txt
kubectl exec -n capstone deploy/hello-app -- python -c "import urllib.request as u; print(u.urlopen('http://localhost:5000').read())"
kubectl delete $(kubectl get pods -n capstone -o name) -n capstone
```

`q10-image4.png`

![Config file and count before deletion](screenshots/screenshots/q10-image4.png)

### 5. Called the app again after the new pod started.

```
kubectl rollout status deployment/hello-app -n capstone
kubectl exec -n capstone deploy/hello-app -- python -c "import urllib.request as u; print(u.urlopen('http://localhost:5000').read())"
```

`q10-image5.png`

![Count after deletion](screenshots/screenshots/q10-image5.png)

emptyDir is only temporary and gets cleared when the pod is deleted. PVC stores the data separately, so it is still there for the new pod.

## Q11. Ansible

I used Ansible to deploy the app automatically.

### 1. Checked that Ansible can reach localhost.

```
ansible-galaxy collection install community.docker
ansible -i inventory.ini local -m ping
```

`q11-image1.png`

![Inventory ping](screenshots/screenshots/q11-image1.png)

### 2. Ran the playbook two times.

```
ansible-playbook -i inventory.ini deploy.yml
```

`q11-image2.png`

![First and second runs](screenshots/screenshots/q11-image2.png)

The first run had changed=1 and the second had changed=0, which means Ansible did not redo things that were already done.

## Q12. Jenkins

I made a Jenkins pipeline to test and run the app.

### 1. Installed python3-venv.

```
sudo apt update
sudo apt install python3-venv psmisc -y
```

`q12-image1.png`

![Installing python3-venv](screenshots/screenshots/q12-image1.png)

### 2. Wrote the Jenkinsfile.

`q12-image2.png`

![Jenkinsfile](screenshots/screenshots/q12-image2.png)

### 3. Ran the first build.

`q12-image3.png`

![Build 1 output](screenshots/screenshots/q12-image3.png)

### 4. Changed the greeting, pushed and ran again. Checkout stage:

`q12-image4.png`

![Build 2: checkout](screenshots/screenshots/q12-image4.png)

### 5. Checkout and Setup stages.

`q12-image5.png`

![Build 2: setup](screenshots/screenshots/q12-image5.png)

### 6. Setup and Test stages, test passed.

`q12-image6.png`

![Build 2: test](screenshots/screenshots/q12-image6.png)

### 7. Deploy and Verify stages.

`q12-image7.png`

![Build 2: deploy](screenshots/screenshots/q12-image7.png)

### 8. Build finished with the new greeting.

`q12-image8.png`

![Build 2: new greeting and success](screenshots/screenshots/q12-image8.png)

Jenkins takes the Jenkinsfile from my GitHub repo. JENKINS_NODE_COOKIE=dontKillMe is used so the app is not stopped after the build finishes.
