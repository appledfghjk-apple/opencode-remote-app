from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import subprocess
import threading
import uvicorn

app = FastAPI(title="OpenCode Remote Bridge", version="1.0")

class CommandRequest(BaseModel):
    command: str

@app.get("/")
def read_root():
    return {"status": "online", "message": "OpenCode Remote Bridge is running!"}

@app.post("/execute")
def execute_command(req: CommandRequest):
    try:
        result = subprocess.run(
            req.command,
            shell=True,
            capture_output=True,
            text=True,
            timeout=30
        )
        return {
            "success": True,
            "stdout": result.stdout,
            "stderr": result.stderr,
            "returncode": result.returncode
        }
    except subprocess.TimeoutExpired:
        raise HTTPException(status_code=408, detail="Command execution timed out.")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

def start_ngrok():
    try:
        from pyngrok import ngrok
        # Open a ngrok tunnel to the port 8000
        public_url = ngrok.connect(8888)
        print(f"\n * External Public URL (ngrok): {public_url}\n")
    except Exception as e:
        print(f"\n * ngrok tunnel creation failed (You may need an authtoken): {e}\n")

if __name__ == "__main__":
    # Start ngrok in a separate thread
    threading.Thread(target=start_ngrok, daemon=True).start()
    uvicorn.run(app, host="0.0.0.0", port=8888)
