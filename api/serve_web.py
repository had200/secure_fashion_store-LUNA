import http.server
import ssl
import os
from functools import partial

# On se place dans le dossier où Flutter a généré les fichiers
os.chdir("C:/Users/hp/Desktop/fashion_store/build/web")

PORT = 8080

# Création d'un serveur multi-thread (indispensable pour Cloudflare)
Handler = partial(http.server.SimpleHTTPRequestHandler, directory=os.getcwd())
httpd = http.server.ThreadingHTTPServer(('0.0.0.0', PORT), Handler)

# Configuration SSL
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(certfile="C:/Users/hp/Desktop/fashion_store/api/cert.pem", 
                        keyfile="C:/Users/hp/Desktop/fashion_store/api/key.pem")

httpd.socket = context.wrap_socket(httpd.socket, server_side=True)

print(f"Serveur Web Flutter en HTTPS démarré sur https://192.168.11.131:{PORT}")
httpd.serve_forever()