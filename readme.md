# VS Code server

- This project configures start of VS code server in docker container in order to allow development from remote computers connecting with Remote-SSH or Remote Tunnels
- UI is rendered on developers local VS Code, but this VS Code Server and most extensions run on the current machine. This gives developer native-speed UI and server-side compute
- The core requirement is `all plugins execute on the server`

## Documentation

Read [Documentation](./docs/) for more information about the project.

## Initial setup

- Copy `.env.sample` to `.env` and fill-in the variables
- Start docker compose services

```sh
docker compose down --volumes; docker compose up -d --build
```

- Install plugin `Remote - SSH` (from Microsoft) on your VS Code
- Copy `config.sample` to `config` and fill-in the variables
- Press F1, select `Remote-SSH: Connect to host` and point it to a created config file, it has a structure below

```txt
Host dev
    HostName <vscode-server-ip>
    User node
    Port <vscode-server-ssh-port>
```

- Press F1, select `Remote-SSH: Connect to host` and connect to server `dev`
  - In order to debug connection you can use `putty` and try connect to server on configured port with configured user credentials
- During the first connection VS Code will auto-install the VS Code Server in the container.
- Install `VS Code` plugins to the server side using command below, if module exists it will not be installed.
  - (!) You need to do that every time when you remove `vscode-server` volume.

```sh
docker compose exec --user root vscode-server /usr/local/bin/vscode-install-extensions.sh
```

- Reconnect `VS code` client, check `Plugins / SSH: DEV - INSTALLED` section, you should see a lot of server side plugins

## Todo

- Add access from web browser so the coding sessions are possible from the tablet
  - More: https://code.visualstudio.com/docs/remote/tunnels
- Copilot should be configured to work from the server side and login into GitHub
