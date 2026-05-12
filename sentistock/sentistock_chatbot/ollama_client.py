import json
import os
from typing import Any, Dict, Optional

import requests


OLLAMA_URL = os.getenv("OLLAMA_URL", "http://localhost:11434/api/generate")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "qwen2.5:7b")


class OllamaError(Exception):
    pass


def generate_with_schema(
    prompt: str,
    schema: Dict[str, Any],
    model: Optional[str] = None,
    timeout: int = 120,
) -> Dict[str, Any]:
    payload = {
        "model": model or OLLAMA_MODEL,
        "prompt": prompt,
        "stream": False,
        "format": schema,
    }

    try:
        response = requests.post(OLLAMA_URL, json=payload, timeout=timeout)
        response.raise_for_status()
        data = response.json()
        raw = data.get("response", "").strip()

        if not raw:
            raise OllamaError("Ollama returned an empty response.")

        return json.loads(raw)

    except requests.RequestException as exc:
        raise OllamaError(f"Ollama request failed: {exc}") from exc
    except json.JSONDecodeError as exc:
        raise OllamaError(f"Ollama response was not valid JSON: {exc}") from exc


def generate_text(
    prompt: str,
    model: Optional[str] = None,
    timeout: int = 120,
) -> str:
    payload = {
        "model": model or OLLAMA_MODEL,
        "prompt": prompt,
        "stream": False,
    }

    try:
        response = requests.post(OLLAMA_URL, json=payload, timeout=timeout)
        response.raise_for_status()
        data = response.json()
        return data.get("response", "").strip()

    except requests.RequestException as exc:
        raise OllamaError(f"Ollama request failed: {exc}") from exc