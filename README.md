# aptly

[![Docker image](https://img.shields.io/badge/docker-latest-blue.svg)](https://harbor.windmaker.net/harbor/projects/2/repositories/aptly)

Aptly image that publishes Debian repositories with aptly serve and exposes the aptly REST API with aptly api serve, both in the same container. Packages come from the official aptly repository (repo.aptly.info).


Packages installed:
- aptly-api (1.6.3)
- gnupg (2.4.8-4ubuntu3.1)
- aptly (1.6.3)
- ca-certificates (20261130ubuntu0.26.04.1)

Additional features:
- aptly serve listens on port 8080 (APTLY_SERVE_LISTEN) and serves the published repositories from /var/lib/aptly/public
- aptly api serve listens on port 8081 (APTLY_API_LISTEN) with -no-lock, so the database is only locked per request and both processes can share it
- aptly serve exits when there are no published repositories yet; the start script retries it every APTLY_SERVE_RETRY_INTERVAL seconds (default 10) until something is published through the API
- If aptly api serve stops, the container stops too
- Configuration in /etc/aptly.conf (APTLY_CONFIG) with root_dir /var/lib/aptly; mount a volume there to keep the database, pool and published repositories
- Runs as the aptly-api user (created by the aptly-api package, home /var/lib/aptly-api); signing keys go in /var/lib/aptly-api/.gnupg
- The API has no authentication: do not publish port 8081 outside trusted networks
- Example: docker run -d -v aptly-data:/var/lib/aptly -v aptly-gnupg:/var/lib/aptly-api/.gnupg -p 8080:8080 -p 127.0.0.1:8081:8081 harbor.windmaker.net/services/aptly:1.6.3