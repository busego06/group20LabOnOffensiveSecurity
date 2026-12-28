# HTTPS Setup

## Overview
To set up HTTPS, we use a self-signed root certificate generated using a fresh private key. These can be found in the folder https_conf. This root certificate is then used by the web server to facilitate HTTPS, and both the victim and attacker trust the certificate automatically upon startup. With these changes, the web server now returns a 301 redirect when queried on port 80, and the regular webpage when queried on port 443 using HTTPS.

For more details on how this was set up, refer to the sections below.

## Setting up certificates
We first generate the private key for the webserver using OpenSSL:

```
openssl genpkey -algorithm RSA -out /etc/ssl/private/private_key.pem -pkeyopt rsa_keygen_bits:2048
```

We then generate a certificate using the private key as follows:

```
openssl req -new -x509 -key /etc/ssl/private/private_key.pem -out /etc/ssl/certs/root_certificate.crt -days 365 -addext "subjectAltName=DNS:web.lab,IP:10.10.10.30"
```

> This command generates a new X.509 certificate, self-signed by the private key that was just generated and is valid for 365 days. Note that this command also adds 2 Subject Alternative Names (SANs) to the certificate: web.lab and 10.10.10.30 to ensure the hostname and dns resolved verion will be trusted along with the certificate.

## Setting up the webserver

To set up the webserver to support HTTPS and to send HTTP redirects, we use the config file default.conf which can be found in the http_conf folder. The file has this name to override the existing configuration file in the webserver when specified as a volume.

For HTTPS redirects, we slightly modify the existing configuration file to the following:
```
server {
    listen       80;
    listen  [::]:80;
    server_name  localhost;

    location / {
      return 301 https://$host$request_uri;
    }

    # redirect server error pages to the static page /50x.html
    #
    error_page   500 502 503 504  /50x.html;
    location = /50x.html {
        root   /usr/share/nginx/html;
    }
}
```

> This configuration listens on port 80, and returns a 301 redirect along with https://$host$request_uri in the "Location" header. Furthermore, the error pages are inherited from the default configuration and are unchanged.

To support HTTPS requests, the above configuration is appended by the following snippet:

```
server {
    listen      443 ssl;
    listen      [::]:443 ssl;
    server_name     localhost;

    ssl_certificate "/etc/ssl/certs/root_certificate.crt";
    ssl_certificate_key "/etc/ssl/private/private_key.pem";
    ssl_protocols TLSv1.2 TLSv1.3;

    location / {
        root   /usr/share/nginx/html;
        index  index.html index.htm;
    }
}
```
> This configuration listens on port 443 for HTTPS requests with the certificate and key specified by ssl_certificate and ssl_certificate_key. We then return the same page as the default configuration did when no additional path is specified.

## Trusting the certificates

To ensure both the victim and attacker trust the root certificate, we use the following command parameter in the docker compose yaml:
```
sh -c "cat /tmp/root_certificate.crt | tee -a /etc/ssl/certs/ca-certificates.crt && sleep infinity"
```
> This command adds the contents of root_certificate.crt to the file ca-certificates.crt at container startup, ensuring the certificate is always trusted. After this we still have to call sleep infinity to prevent the container from turning off afterwards.

## Conclusion

Now, when the victim or attacker uses:
```
curl http://10.10.10.30 OR curl http://web.lab
```
The HTTPS redirect will appear, identifiable by "Moved Permanently".
> Note, the attacker does not have DNS resolution, so using web.lab as attacker results in host not found.

When the victim or attacker uses:
```
curl https://10.10.10.30 OR curl https://web.lab
```
The default webpage appears, identifiable by "Welcome to nginx!"

To verify the redirect works appropriately, one can use the following command on the attacker or victim:
```
curl -L http://10.10.10.30
```
Which will return the webpage "Welcome to nginx!", as the -L flag follows redirects using the "Location" header.