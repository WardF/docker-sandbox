# docker-sandbox
Docker Sandbox scaffolding.

This repo contains the scaffolding for a generic docker sandbox environment.  It should ignore the contents except for .github, .vscode, .gitignore.  The goal is that you can fill this directory with various projects, and use the top level sandbox to query the various projects, independently or between each other. 

## Creating a sandbox

    $ sbx create copilot .

## Additional Resources

* https://www.docker.com/blog/run-openclaw-securely-in-docker-sandboxes/ - Run local model in the sandbox