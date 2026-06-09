import requests

from config import OLLAMA_MODEL, OLLAMA_URL


class OllamaError(Exception):
    pass


def generate_text(prompt: str, timeout: int = 300) -> str:
    """
    Ollama 로컬 LLM에게 프롬프트를 보내고 응답 텍스트를 받는다.
    """
    payload = {
        "model": OLLAMA_MODEL,
        "prompt": prompt,
        "stream": False,
    }

    try:
        response = requests.post(
            OLLAMA_URL,
            json=payload,
            timeout=timeout,
        )
        response.raise_for_status()

        data = response.json()
        return data.get("response", "").strip()

    except requests.RequestException as exc:
        raise OllamaError(f"Ollama request failed: {exc}") from exc
