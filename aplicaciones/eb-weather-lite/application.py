"""Aplicación ligera Flask para despliegue administrado en AWS Elastic Beanstalk (Módulo 12)."""

import os
import socket
from datetime import datetime, timezone
from flask import Flask, jsonify

application = Flask(__name__)
APP_VERSION = os.getenv("APP_VERSION", "1.0")


@application.route("/")
def home():
    return f"""<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"><title>Monitor Climático EB v{APP_VERSION}</title></head>
<body style="font-family:Segoe UI,Arial,sans-serif;max-width:760px;margin:2rem auto;color:#1f2937;">
  <h1 style="color:#991b1b;">Monitor Climático de Colombia — Elastic Beanstalk v{APP_VERSION}</h1>
  <p>Despliegue administrado (Single Instance, <code>us-east-2</code>, <code>Project=Taller2-AWS</code>).</p>
  <p>Nodo: <code>{socket.gethostname()}</code> · UTC: <code>{datetime.now(timezone.utc).isoformat()}</code></p>
  <p><a href="/health">/health</a></p>
</body></html>"""


@application.route("/health")
def health():
    return jsonify(
        {
            "status": "ok",
            "service": "taller2-eb-weather-lite",
            "version": APP_VERSION,
            "hostname": socket.gethostname(),
            "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        }
    )


if __name__ == "__main__":
    application.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")))
