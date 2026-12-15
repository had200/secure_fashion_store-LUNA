import re

path = r"C:\xampp\apache\conf\extra\httpd-ssl.conf"
with open(path, "r", encoding="latin-1") as f:
    content = f.read()

vhost = """<VirtualHost _default_:443>
    DocumentRoot "C:/xampp/htdocs"
    ServerName 192.168.1.12:443
    ServerAdmin admin@localhost
    ErrorLog "logs/ssl_error.log"
    TransferLog "logs/ssl_access.log"

    SSLEngine on
    SSLCertificateFile "C:/xampp/ssl/server.crt"
    SSLCertificateKeyFile "C:/xampp/ssl/server.key"

    <FilesMatch "\\.(cgi|shtml|phtml|php)$">
        SSLOptions +StdEnvVars
    </FilesMatch>

    <Directory "C:/xampp/htdocs">
        SSLOptions +StdEnvVars
        AllowOverride All
        Require all granted
    </Directory>

    BrowserMatch "MSIE [2-5]" nokeepalive ssl-unclean-shutdown downgrade-1.0 force-response-1.0
</VirtualHost>"""

content = re.sub(r"<VirtualHost _default_:443>.*?</VirtualHost>", vhost, content, flags=re.DOTALL)

with open(path, "w", encoding="latin-1") as f:
    f.write(content)

print("VHOST_APPLIED_SUCCESSFULLY")
