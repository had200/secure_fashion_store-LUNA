"""
Génère cert.pem et key.pem pour l'IP 10.239.2.131
en utilisant uniquement la stdlib Python + OpenSSL via subprocess.
"""
import subprocess, sys, pathlib, textwrap

IP = "192.168.1.21"
HERE = pathlib.Path(__file__).parent

# Script OpenSSL via Python ssl / cffi (utilise l'OpenSSL embarqué dans Python)
SCRIPT = textwrap.dedent(f"""
import ssl, os, ipaddress, datetime

try:
    from cryptography import x509
    from cryptography.x509.oid import NameOID
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import rsa
    from cryptography.hazmat.backends import default_backend

    key = rsa.generate_private_key(65537, 2048, default_backend())
    subject = issuer = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "{IP}")])
    cert = (
        x509.CertificateBuilder()
        .subject_name(subject).issuer_name(issuer)
        .public_key(key.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(datetime.datetime.utcnow())
        .not_valid_after(datetime.datetime.utcnow() + datetime.timedelta(days=825))
        .add_extension(x509.SubjectAlternativeName([
            x509.IPAddress(ipaddress.IPv4Address("{IP}")),
            x509.IPAddress(ipaddress.IPv4Address("127.0.0.1")),
        ]), critical=False)
        .add_extension(x509.BasicConstraints(ca=True, path_length=None), critical=True)
        .sign(key, hashes.SHA256(), default_backend())
    )
    with open("key.pem", "wb") as f:
        f.write(key.private_bytes(
            serialization.Encoding.PEM,
            serialization.PrivateFormat.TraditionalOpenSSL,
            serialization.NoEncryption()
        ))
    with open("cert.pem", "wb") as f:
        f.write(cert.public_bytes(serialization.Encoding.PEM))
    print(f"[OK] cert.pem et key.pem générés pour IP {IP} (825 jours).")
except ImportError as e:
    print(f"[ERREUR] Module manquant: {{e}}")
    print("Installe: pip install cryptography")
    raise SystemExit(1)
""")

result = subprocess.run(
    [sys.executable, "-c", SCRIPT],
    cwd=str(HERE),
    capture_output=False,
)
sys.exit(result.returncode)
