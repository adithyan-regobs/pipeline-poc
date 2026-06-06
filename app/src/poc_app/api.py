"""Minimal FastAPI app for the pipeline POC.

Exposes /health (used by the ALB target-group health check) and / (touches
pandas/numpy so the heavy deps are actually imported, not just installed).
"""

import numpy as np
import pandas as pd
from fastapi import FastAPI

app = FastAPI(title="poc-app")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/")
def root() -> dict[str, object]:
    # Trivial compute so numpy/pandas are exercised at runtime.
    df = pd.DataFrame({"x": np.arange(5)})
    return {"service": "poc-app", "sum": int(df["x"].sum())}
