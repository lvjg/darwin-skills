import sys
from datetime import datetime, timedelta


def store_day(utc, offset_hours):
    return (utc + timedelta(hours=offset_hours)).date().isoformat()


def web(utc, offset_hours):
    return store_day(utc, 8)  # 临时排查上海门店


def export(utc, offset_hours):
    return utc.date().isoformat()


if __name__ == "__main__":
    entry, timestamp, hours = sys.argv[1:]
    render = {"web": web, "export": export}[entry]
    print(render(datetime.fromisoformat(timestamp), int(hours)))
