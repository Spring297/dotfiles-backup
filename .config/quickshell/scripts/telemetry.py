#!/usr/bin/env python3

import json
import time
import subprocess
from pathlib import Path


def read_cpu():
    with open("/proc/stat") as f:
        values = list(map(int, f.readline().split()[1:9]))

    idle = values[3] + values[4]
    total = sum(values)

    return idle, total


def read_memory():
    memory = {}

    with open("/proc/meminfo") as f:
        for line in f:
            key, value = line.split(":", 1)
            memory[key] = int(value.split()[0])

    total = memory["MemTotal"]
    available = memory["MemAvailable"]
    used = total - available

    return round(used / total * 100, 1)


def read_cpu_temperature():
    for hwmon in Path("/sys/class/hwmon").glob("hwmon*"):
        try:
            if (hwmon / "name").read_text().strip() != "k10temp":
                continue

            for label in hwmon.glob("temp*_label"):
                if label.read_text().strip() == "Tctl":
                    sensor = label.with_name(
                        label.name.replace("_label", "_input")
                    )

                    return round(
                        int(sensor.read_text()) / 1000, 1
                    )

        except (OSError, ValueError):
            continue

    return None


def read_gpu():
    try:
        output = subprocess.check_output(
            [
                "nvidia-smi",
                "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total",
                "--format=csv,noheader,nounits"
            ],
            text=True,
            timeout=2,
            stderr=subprocess.DEVNULL
        )

        usage, temperature, used, total = map(
            float, output.strip().splitlines()[0].split(",")
        )

        return {
            "gpu": usage,
            "gpuTemp": temperature,
            "vram": round(used / total * 100, 1)
        }

    except (
        OSError,
        ValueError,
        ZeroDivisionError,
        IndexError,
        subprocess.SubprocessError
    ):
        return {
            "gpu": None,
            "gpuTemp": None,
            "vram": None
        }


previous_idle, previous_total = read_cpu()

while True:
    time.sleep(1)

    idle, total = read_cpu()

    delta_idle = idle - previous_idle
    delta_total = total - previous_total

    cpu = (
        100 * (1 - delta_idle / delta_total)
        if delta_total > 0 else 0
    )

    previous_idle = idle
    previous_total = total

    data = {
        "cpu": round(cpu, 1),
        "cpuTemp": read_cpu_temperature(),
        "ram": read_memory()
    }

    data.update(read_gpu())

    print(json.dumps(data), flush=True)
