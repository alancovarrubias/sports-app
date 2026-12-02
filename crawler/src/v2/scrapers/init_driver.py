import glob
import os
import signal

from selenium import webdriver
from selenium.webdriver.chrome.options import Options

_ORPHANABLE_PROCESS_NAMES = {"chrome", "chromedriver", "chrome_crashpad"}


def _kill_orphaned_browsers():
    """Kill any chrome/chromedriver process still running before starting a new one.

    This Flask process serves one request at a time, so at most one browser
    should ever legitimately exist. A browser can still be found here if a
    prior request's cleanup never ran -- most commonly the kernel's OOM
    killer taking out one process in a browser's tree (e.g. a single heavy
    renderer) while leaving siblings alive, which no quit()-time cleanup
    can reach since those processes are no longer tracked by any Python
    object. Never touches PID 1 (this Flask process itself).
    """
    for comm_path in glob.glob("/proc/[0-9]*/comm"):
        pid = comm_path.split("/")[2]
        if pid == "1":
            continue
        try:
            with open(comm_path) as f:
                name = f.read().strip()
        except OSError:
            continue
        if name in _ORPHANABLE_PROCESS_NAMES:
            try:
                os.kill(int(pid), signal.SIGKILL)
            except OSError:
                pass


def init_driver():
    _kill_orphaned_browsers()
    chrome_options = Options()
    chrome_options.add_argument("--headless")
    chrome_options.add_argument("--no-sandbox")
    chrome_options.add_argument("--disable-dev-shm-usage")
    chrome_options.add_argument("--disable-gpu")
    chrome_options.page_load_strategy = "eager"
    return webdriver.Chrome(options=chrome_options)