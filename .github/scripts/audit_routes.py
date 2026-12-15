"""Kiểm tra các tên miền cụ thể theo đúng ranh giới nhãn DNS, không thực hiện kết nối."""
from pathlib import Path

RULES = Path(__file__).resolve().parents[2] / "Rules"
UPLOAD = {"firebasestorage.googleapis.com", "cdn.locketcamera.com", "storage.googleapis.com",
          "firestore.googleapis.com", "securetoken.googleapis.com", "firebaseinstallations.googleapis.com"}


def read_rules(name):
    rows = []
    for line in (RULES / (name + ".list")).read_text(encoding="utf-8").splitlines():
        fields = line.partition("#")[0].strip().split(",")
        kind = fields[0].strip().upper()
        if kind in ("DOMAIN", "DOMAIN-SUFFIX", "DOMAIN-KEYWORD"):
            value = fields[1].strip().lower().rstrip(".")
            if not value:
                raise ValueError(name)
            rows.append((kind, value))
    if not rows:
        raise ValueError(name)
    return rows


def matches(host, rule):
    kind, value = rule
    host = host.lower().rstrip(".")
    if kind == "DOMAIN":
        return host == value
    if kind == "DOMAIN-SUFFIX":
        return host == value or host.endswith("." + value)
    if kind == "DOMAIN-KEYWORD":
        return value in host
    raise ValueError(kind)


def conflicts(hosts, lists):
    return sorted((host, name, rule) for host in hosts for name, rules in lists.items()
                  for rule in rules if matches(host, rule))


def main():
    direct = {name: read_rules(name) for name in ("Banking_VN", "Direct", "Gaming_Direct")}
    blocked = {name: read_rules(name) for name in ("Ads", "Gambling", "Tracking")}
    proxy = {name: read_rules(name) for name in ("Proxy", "Streaming_Proxy", "AI_Proxy")}
    protected = UPLOAD | {v for rows in direct.values() for k, v in rows if k != "DOMAIN-KEYWORD"}
    errors = conflicts(protected, blocked)
    optional = conflicts(protected, proxy)
    print(f"{len(protected)} tên miền kiểm tra, {len(errors)} trùng danh sách chặn, "
          f"{len(optional)} trường hợp cần xét thứ tự định tuyến.")
    for host, name, rule in optional:
        print(f"{host} / {name} / {rule[1]}")
    if errors:
        raise ValueError(errors)


if __name__ == "__main__":
    main()
