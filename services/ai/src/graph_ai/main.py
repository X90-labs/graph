import uvicorn
from fastapi import FastAPI

from graph_ai.config import Settings

settings = Settings()
app = FastAPI(
    title="Graph AI",
    summary="Technical starter for the Graph AI and research intelligence service.",
    version="0.1.0",
    root_path=settings.ai_root_path,
)


@app.get("/")
def index() -> dict[str, str]:
    return {"service": "graph-ai"}


@app.get("/health")
def health() -> dict[str, str]:
    return {"service": "graph-ai", "status": "ok"}


def run() -> None:
    uvicorn.run(
        "graph_ai.main:app",
        host=settings.ai_host,
        port=settings.ai_port,
        reload=settings.ai_reload,
        reload_dirs=["src"] if settings.ai_reload else None,
    )


if __name__ == "__main__":
    run()
