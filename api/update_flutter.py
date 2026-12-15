import re

# 1. auth_service.dart
with open("lib/services/auth_service.dart", "r", encoding="utf-8") as f:
    c = f.read()

c = re.sub(
    r"static String get baseUrl =>.*?;",
    'static String get baseUrl => "https://192.168.1.12/products_api";',
    c,
    flags=re.DOTALL
)
c = c.replace("'$baseUrl/auth/login'", "'$baseUrl/login.php'")
c = c.replace("'$baseUrl/auth/logout'", "'$baseUrl/logout.php'")
c = c.replace("'$baseUrl/auth/me'", "'$baseUrl/me.php'")

with open("lib/services/auth_service.dart", "w", encoding="utf-8") as f:
    f.write(c)

# 2. product_api.dart
with open("lib/services/product_api.dart", "r", encoding="utf-8") as f:
    c2 = f.read()

c2 = re.sub(
    r"static const String baseUrl =.*?;",
    'static const String baseUrl = "https://192.168.1.12/products_api";',
    c2
)
c2 = c2.replace("'$baseUrl/lab/search'", "'$baseUrl/search.php'")
c2 = c2.replace("'$baseUrl/secure/search'", "'$baseUrl/search.php'")

with open("lib/services/product_api.dart", "w", encoding="utf-8") as f:
    f.write(c2)

print("FLUTTER_CONFIGURED_FOR_APACHE_HTTPS")
