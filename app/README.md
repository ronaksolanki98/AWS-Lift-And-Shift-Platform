# Application Artifact Contract

This repository manages infrastructure and deployment orchestration for an existing Java WAR application. The application source code is intentionally not stored here.

Expected deployment contract:

- A build pipeline or external artifact process publishes `ROOT.war` or equivalent WAR content to S3
- Terraform passes the artifact location into the application user-data template
- Application instances download the WAR and deploy it into Tomcat during bootstrap

Optional:

- A custom `application.properties` file can also be published to S3 and injected after deployment

This keeps the infrastructure repository cleanly separated from the application source repository.
