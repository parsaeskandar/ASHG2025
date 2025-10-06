import shutil
import os

# Configuration file for jupyterhub-demo
c = get_config()

# Use DummyAuthenticator and SimpleSpawner
c.JupyterHub.spawner_class = "simple"
c.JupyterHub.authenticator_class = "dummy"

c.DummyAuthenticator.password = "ashg2025"

c.DummyAuthenticator.admin_users = {"inst_admin"}

# Start users in the project directory under the host-mounted volume
c.Spawner.notebook_dir = "/Users/seeskand/Documents/ASHG/workshop-hprc-ASHG2025/data/giraffe-deepvariant-rhce"
c.Spawner.default_url = "/lab/tree/"

# Ensure persistent temp & miniwdl defaults under /data
c.Spawner.environment = {
    "TMPDIR": "/Users/seeskand/Documents/ASHG/workshop-hprc-ASHG2025/data/tmp",
    "MINIWDL__FILE_IO__ROOT": "/Users/seeskand/Documents/ASHG/workshop-hprc-ASHG2025/data",
    "MINIWDL__DOCKER__SWARM__ENABLED": "false",
    "MINIWDL__FILE_IO__CHOWN": "false",
    # Respect DOCKER_HOST from container env/run args (socket or TCP)
    "DOCKER_HOST": os.environ.get("DOCKER_HOST", "unix:///var/run/docker.sock"),
}

def ensure_data_tmp(spawner):
    try:
        os.makedirs('/Users/seeskand/Documents/ASHG/workshop-hprc-ASHG2025/data/tmp', exist_ok=True)
    except Exception as e:
        # Don't block user spawn on temp dir; just log
        spawner.log.warning(f"ensure_data_tmp skipped: {e}")

c.Spawner.pre_spawn_hook = ensure_data_tmp
