\# MITM Lab — environment setup



An isolated Docker network for the 2IC80 MITM tool (ARP poisoning → DNS spoofing → SSL stripping). Everything runs in containers on a private `10.10.10.0/24`. \*\*Nothing touches the campus network.\*\* Only Docker is required on each machine — no VPN, no shared host; each member runs their own copy.



\## Nodes

| Container  | IP          | Role                             |

|------------|-------------|----------------------------------|

| attacker   | 10.10.10.10 | runs the tool (NET\_ADMIN/NET\_RAW)|

| victim     | 10.10.10.20 | target                           |

| webserver  | 10.10.10.30 | nginx, served as `web.lab`       |

| dnsserver  | 10.10.10.40 | dnsmasq, resolves `web.lab`      |



\## 1. Install Docker

\- \*\*Windows / macOS:\*\* Docker Desktop. On Windows choose \*Per-user installation → WSL 2\*.

\- \*\*Linux:\*\* Docker Engine + Compose plugin, then `sudo usermod -aG docker $USER` and log out/in.



Verify:

```

docker run hello-world

docker compose version

```



\## 2. Start the lab

Run from the repo folder (the one containing `docker-compose.yml`):

```

docker compose up -d

docker compose ps        # all 4 should say "running"

```

`dnsserver` installs dnsmasq on first start (\~15s); if it's briefly "restarting", wait and re-run `docker compose ps`.



\## 3. Test the connections

```

\# victim reaches the web server

docker compose exec victim ping -c2 10.10.10.30



\# DNS: victim resolves web.lab via dnsserver  (expect 10.10.10.30)

docker compose exec victim dig +short web.lab



\# victim fetches the site by name

docker compose exec victim curl -s http://web.lab



\# attacker is L2-adjacent to victim (precondition for ARP poisoning)

docker compose exec attacker arping -c2 10.10.10.20

```

All four passing = the environment is good.



\## 4. Useful commands

```

docker compose exec attacker bash     # open a shell inside a container (swap the name)

docker compose exec victim ip neigh   # victim's ARP table — watch poisoning land here

docker compose logs -f dnsserver      # follow one container's logs

docker compose down                   # stop and remove everything

docker compose down \&\& docker compose up -d   # full reset

```



\## Notes

\- \*\*Windows / PowerShell:\*\* a pipe like `| head` runs on your laptop, not in the container, and Windows has no `head`. Push it into the container with `sh -c`:

&#x20; `docker compose exec victim sh -c "curl -s http://web.lab | head"`

\- Indentation in `docker-compose.yml` is \*\*spaces, never tabs\*\*.

