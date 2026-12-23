
import os
import json
from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv()

client = genai.Client(
    api_key=os.environ["GEMINI_API_KEY"],
    http_options=types.HttpOptions(
        timeout=60000,
        retry_options=types.HttpRetryOptions(
            attempts=1
        )
    )
)

MODEL = os.environ["GEMINI_MODEL"]


def analyser_message(message, historique="", genres=None):

    prompt = f"""
    Tu es ChatMood, assistant cinéma de IRIS.
    Réponds naturellement dans la langue de l'utilisateur.
    Détecte son humeur et ses préférences de films.
    Utilise uniquement les genres autorisés.

    Genres autorisés : {genres or []}
    Historique : {historique}
    Message : {message}

    Réponds uniquement en JSON :
    {{
        "message": "Réponse courte et naturelle",
        "humeur": "",
        "genres": []
    }}
    """

    response = client.models.generate_content(
        model=MODEL,
        contents=prompt,
        config=types.GenerateContentConfig(
            response_mime_type="application/json",
            temperature=0.7,
            max_output_tokens=512,
            thinking_config=types.ThinkingConfig(
                thinking_level="low"
            )
        )
    )

    return json.loads(response.text)
