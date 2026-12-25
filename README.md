# Assignment Submission Portal (CSC418 DevOps)
 
Node.js portal where students submit their name, registration number, assignment title and a submission URL.
The portal runs in Docker, keeps its data in a named volume, and is tested and deployed by a Jenkins pipeline.
 
- **Repository:** https://github.com/maryam-ca/Lab-Mid-Devops
- **Docker Hub image:** https://hub.docker.com/r/maryam5893/submission-portal/tags
 
## Configuration
 
| Variable | Purpose | Value in the image |
|---|---|---|
| `DATA_DIR` | Directory that holds `submissions.json` | `/data` |
| `PORT` | Port the portal listens on | `3000` |
 
The portal listens on `0.0.0.0`. The tests keep their data in memory and never write to `DATA_DIR`.
 
## Method 1: Dockerfile
 
```bash
# Build the image
docker build -t submission-portal:1.0 .
 
# Start the portal at http://localhost:3000
docker run -d --name portal -p 3000:3000 -v portal-data:/data submission-portal:1.0
 
# Run the tests in a container
docker run --rm submission-portal:1.0 npm test
```
 
Check persistence: save a submission, then replace the container. The submission is still listed.
 
```bash
docker rm -f portal
docker run -d --name portal -p 3000:3000 -v portal-data:/data submission-portal:1.0
```
 
Remove this container before using Method 2, because both methods use port 3000:
 
```bash
docker rm -f portal
```
 
## Method 2: Docker Compose
 
```bash
# Build the image and start the portal at http://localhost:3000
docker compose up -d --build
 
# Run the tests through the test service
docker compose run --rm test
```
 
Check persistence: save a submission, then stop and start the setup. The submission is still listed.
 
```bash
docker compose down
docker compose up -d
```
 
`docker compose down` keeps the `portal-data` volume.
`docker compose down -v` also deletes the volume, so **all saved submissions are permanently lost**.
 
## Jenkins
 
Jenkins runs in a container that has the Docker CLI and Docker Compose:
 
```bash
docker build -t jenkins-docker ./jenkins
docker run -d --name jenkins --restart unless-stopped -p 9095:8080 -v jenkins_home:/var/jenkins_home -v /var/run/docker.sock:/var/run/docker.sock jenkins-docker
```
 
The job uses **Pipeline script from SCM** with this repository, branch `*/main` and script path `Jenkinsfile`.
 
A GitHub webhook starts a build on every push. GitHub cannot reach localhost, so smee.io relays the webhook.
Keep this command running (the two slashes at the end are required by smee-client 5):
 
```bash
npx smee-client --url https://smee.io/YOUR_CHANNEL --target http://localhost:9095/github-webhook//
```
 
### Pipeline stages
 
| Stage | What it does |
|---|---|
| Docker Check | Prints the Docker and Docker Compose versions |
| Build | Builds the image and tags it with the Jenkins build number |
| Test with Docker | Runs the tests with `docker run` |
| Test with Compose | Runs the same tests through the Compose `test` service |
| Deploy | Updates the portal on the same named volume |
| Push to Docker Hub | Pushes the image, tagged with the commit SHA |
| Health Check | Waits until the portal is healthy and answers an HTTP request |
 
A failing test fails the build and skips the later stages, so the running portal and its data stay unchanged.
Test results are published as a JUnit report, and test containers are removed after every run.
 
The Docker Hub login is stored in Jenkins as the credential `dockerhub-creds`. No passwords or tokens are kept in this repository.
 
## Inspect the data volume
 
```bash
docker volume ls
docker volume inspect portal-data
```
 
## Run without Docker
 
Requires Node.js 20 or later.
 
```bash
npm start
npm test
```
 
## Midterm files
 
`.github/workflows/ci.yml`, `receiver/` and `scripts/` belong to the midterm. They are kept in the repository but are not part of the Jenkins pipeline.
 