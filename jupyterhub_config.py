import shutil
import os

# Configuration file for jupyterhub-demo
c = get_config()

# Bind on all interfaces inside the container
c.JupyterHub.bind_url = "http://0.0.0.0:8000"

# Use DummyAuthenticator and SimpleSpawner
c.JupyterHub.spawner_class = "simple"
c.JupyterHub.authenticator_class = "dummy"

c.DummyAuthenticator.password = "ashg2025"

c.DummyAuthenticator.admin_users = {"inst_admin"}

# Open classic Notebook by default (works without jupyterlab installed)
c.Spawner.default_url = "/tree"

# try to init the workspace with some files
def init_working_directory(spawner):
    # Use host-visible path for notebooks & MiniWDL, avoiding /tmp
    data_dir = os.environ.get('DATA_DIR', '/data')
    # Start users directly in DATA_DIR so Docker sees identical paths
    if os.path.isdir(data_dir):
        spawner.notebook_dir = data_dir
    else:
        # fallback to home if DATA_DIR missing
        spawner.notebook_dir = "/home/" + spawner.user.name

c.Spawner.pre_spawn_hook = init_working_directory
