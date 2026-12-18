import os
from flask import Flask, jsonify

app = Flask(__name__)
ENV = os.getenv("APP_ENV", "LOCAL")

@app.get("/")
def home():
    return f"""
    <html><body style="font-family:sans-serif;text-align:center;margin-top:12%">
      <h1>CI/CD Demo App</h1>
      <h2 style="color:#1A5FB4">Environment: {ENV}</h2>
      <p>Version 1 - deployed by the pipeline</p>
    </body></html>
    """

@app.get("/health")
def health():
    return jsonify(status="ok", environment=ENV)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
