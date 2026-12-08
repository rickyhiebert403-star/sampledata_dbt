import os
import time
from pathlib import Path

import httpx
from dotenv import load_dotenv
from prefect import flow, task
from prefect_dbt import PrefectDbtRunner, PrefectDbtSettings

load_dotenv(Path(__file__).resolve().parent.parent / ".env")

API = os.environ["AIRBYTE_API_URL"]
TOKEN_URL = os.environ["AIRBYTE_TOKEN_URL"]
CLIENT_ID = os.environ["AIRBYTE_CLIENT_ID"]
CLIENT_SECRET = os.environ["AIRBYTE_CLIENT_SECRET"]
CONN_FAKER = os.environ["AIRBYTE_CONNECTION_ID_FAKER"]
CONN_MYSQL = os.environ["AIRBYTE_CONNECTION_ID_MYSQL"]
DBT_PROJECT_DIR = os.environ["DBT_PROJECT_DIR"]
DBT_PROFILES_DIR = os.environ["DBT_PROFILES_DIR"]


def auth_headers(client: httpx.Client) -> dict:
    # El token dura 15 minutos: se pide uno nuevo en cada llamada
    r = client.post(TOKEN_URL, json={
        "client_id": CLIENT_ID,
        "client_secret": CLIENT_SECRET,
        "grant-type": "client_credentials",
    })
    r.raise_for_status()
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


@task(retries=2, retry_delay_seconds=60)
def sync_airbyte(connection_id: str, nombre: str) -> int:
    with httpx.Client(timeout=30) as client:
        created = client.post(
            f"{API}/jobs",
            json={"jobType": "sync", "connectionId": connection_id},
            headers=auth_headers(client),
        )
        created.raise_for_status()
        job_id = created.json()["jobId"]
        print(f"[{nombre}] job {job_id} iniciado")

        limite = time.time() + 30 * 60
        while time.time() < limite:
            job = client.get(f"{API}/jobs/{job_id}", headers=auth_headers(client))
            job.raise_for_status()
            status = job.json()["status"]
            if status == "succeeded":
                print(f"[{nombre}] sync exitoso")
                return job_id
            if status in {"failed", "cancelled", "incomplete"}:
                raise RuntimeError(f"[{nombre}] sync terminó en estado {status}")
            time.sleep(10)
        raise TimeoutError(f"[{nombre}] el sync superó 30 minutos")


@task(retries=1, log_prints=True)
def build_dbt(select: str | None = None):
    settings = PrefectDbtSettings(
        project_dir=DBT_PROJECT_DIR,
        profiles_dir=DBT_PROFILES_DIR,
    )
    runner = PrefectDbtRunner(settings=settings)
    command = ["build"]
    if select:
        command += ["--select", select]
    runner.invoke(command)


@flow(name="sampledata-elt", log_prints=True)
def elt_pipeline(run_extract: bool = True, dbt_select: str | None = None):
    if run_extract:
        sync_airbyte(CONN_FAKER, "faker")
        sync_airbyte(CONN_MYSQL, "bundesbank")
    build_dbt(select=dbt_select)
    return {"status": "success"}


if __name__ == "__main__":
    elt_pipeline.serve(
        name="sampledata-daily",
        cron="0 6 * * *",
        parameters={"run_extract": True, "dbt_select": None},
        tags=["sampledata", "bundesbank"],
    )