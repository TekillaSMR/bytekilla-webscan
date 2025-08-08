# BYTEKILLA WebScan

Auditoría básica de sitios web desde terminal con menú interactivo.

> **Aviso legal:** Esta herramienta es para fines educativos y auditorías **autorizadas**. El autor no se hace responsable del uso indebido. Úsala únicamente en sistemas propios o con permiso explícito.

## Características
- Limpieza automática de `http(s)://` y rutas.
- WHOIS, DNS lookup, WhatWeb (tecnologías).
- Nmap (top 1000 puertos) resolviendo IP del dominio.
- Nikto (vulnerabilidades comunes).
- Revisión de encabezados de seguridad HTTP.
- Prueba de método HTTP TRACE.
- Menú interactivo estilo TUI (con arte ASCII de *BYTEKILLA*).

## Requisitos
```bash
sudo apt update
sudo apt install -y figlet whatweb nmap nikto dnsutils curl
```

## Uso
```bash
chmod +x bytekilla-webscan.sh
./bytekilla-webscan.sh
```
Ingresa el dominio (con o sin `https://`) y elige las opciones del menú. 

## Licencia
MIT. Ver `LICENSE`.

fotos de la herraienta <img width="1299" height="804" alt="Captura de pantalla 2025-08-07 215302" src="https://github.com/user-attachments/assets/2d829aaf-39b9-4a6f-b6f4-f55f20a7bfac" />
<img width="1314" height="809" alt="Captura de pantalla 2025-08-07 215152" src="https://github.com/user-attachments/assets/037a0d11-43ad-4a60-ac72-5970d50ac6fb" />



