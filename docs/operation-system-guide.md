---
description: Operation system operations guide
applyTo: "**"
alwaysApply: true
---
# Operation system level actions

- Before decide which commands to run in OS check if correspondent MCP servers are accessible. Work through MCP is preferable.
- Before decide which commands to run in OS check in which operation system you are working and which command line (shell program) is used and build commands correspondingly.
- When create shell commands combination for small amounts of data (< 1Mb) prefer combinations which works fully in-memory

## Starting commands

- In Windows OS take into account that the shell commands will be started in `powershell`
- When start several commands in Windows `powershell` use semicolon for splitting the commands
- Do not use `docker-compose`, use more modern `docker compose` instead
- When perform command `echo` wrap arguments into double quotes
- When you want to start several commands in `powershell` separate them by a semicolon sign
- In `powershell` instead of `grep` command use `findstr` or `Select-String -Pattern`
- In `powershell` instead of `head` command use `Select-Object`, e.g. instead of `head -20` `Select-Object -First 20`
- In `powershell` instead of `tail` command use `Select-Object`, e.g. instead of `tail -20` use `Select-Object -Last 20`
- In `powershell` for view content of the file use `Get-Content`, e.g. `Get-Content -Path some-file.json -Raw`
  - Also you can search in file content by pattern using `Select-String`, eg.g `Get-Content -Path some-file.json -Raw | Select-String -Pattern "sku-pattern" -CaseSensitive`

## Folder creation in agent mode

- In Windows OS create folders using command `mkdir` and use forward slashes, e.g. `mkdir ./folder`. If several folders needed then separate them by the coma, e.g. `mkdir ./folder1, ./folder1/name, ./folder2/name3`.
- In Unix type OS create folders using command `mkdir`, if several folders needed to be created then separate them by the space.
- When create folder put inside `README.md` file with a section `About` containing a short description about the folder purpose as shown below

```md
# Short title
A short description about the folder purpose.
```

## Access websites from the command line

-- Use Test-NetConnection to check if the host is reachable and if a specific port (like 80 for HTTP) is open:

```sh
Invoke-WebRequest -Uri "http://192.168.20.55"
```

-- Use Invoke-WebRequest to fetch the page

```sh
Invoke-WebRequest -Uri "http://192.168.20.55"
```

## Temp folder usage

When it is required to create an intermediate script or put data file use [temp](../temp) folder.
