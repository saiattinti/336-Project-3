"""Authenticated SSH transport; trust only previously verified host keys."""
import os
import shlex

def connect(username, password):
    import paramiko
    client = paramiko.SSHClient()
    client.load_system_host_keys()
    shared = '/var/lib/sss/pubconf/known_hosts'
    if os.path.isfile(shared) and os.access(shared, os.R_OK):
        client.load_system_host_keys(shared)
    client.set_missing_host_key_policy(paramiko.RejectPolicy())
    try:
        client.connect(os.getenv('ILAB_HOST', 'ilab.cs.rutgers.edu'), username=username, password=password, timeout=20, auth_timeout=30, banner_timeout=30, look_for_keys=False, allow_agent=False)
    except Exception:
        client.close()
        raise
    return client

def run_select(connection, sql):
    # SSH starts in the user's home directory.
    python = os.getenv('ILAB_PYTHON', 'cs336-p3/.venv/bin/python')
    script = os.getenv('ILAB_SCRIPT', 'cs336-p3/ilab_script.py')
    command = shlex.join([python, script, sql])
    stdin, stdout, stderr = connection.exec_command(command, timeout=90)
    stdin.close()
    # Drain both streams concurrently to avoid SSH channel deadlock.
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(max_workers=2) as pool:
        out = pool.submit(stdout.read)
        err = pool.submit(stderr.read)
        try:
            output, errors = out.result(timeout=100), err.result(timeout=100)
        except Exception:
            stdout.channel.close()
            raise
    if stdout.channel.recv_exit_status() != 0:
        raise RuntimeError('Remote query failed: ' + errors.decode('utf-8', errors='replace').strip()[:1000])
    return output.decode('utf-8').strip()
