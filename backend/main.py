import logging

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from gemini_service import analyser_message

app = FastAPI(title="IRIS ChatMood API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    # Flutter Web chooses a development port unless --web-port is provided.
    allow_origin_regex=r"http://(?:localhost|127\.0\.0\.1)(?::[0-9]+)?",
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=2000)
    historique: str = Field(default="", max_length=12000)
    genres: list[str] = Field(default_factory=list)


@app.get("/")
def accueil():
    return {
        "application": "IRIS",
        "service": "ChatMood",
        "status": "online"
    }


@app.post("/chat")
def chat(request: ChatRequest):
    try:
        return analyser_message(
            request.message,
            request.historique,
            request.genres
        )

    except Exception:
        logging.exception("Erreur Gemini")
        raise HTTPException(
            status_code=502,
            detail="Service Gemini indisponible"
        )
