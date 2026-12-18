"""Find and download openly licensed Wikimedia Commons image candidates.

This script never marks a download as exercise-verified: names and licence
metadata alone cannot prove that an image depicts the correct movement. Every
candidate requires visual review before its path can be assigned in exercises.json.
No credentials, paywalls, or access controls are used.
"""
import argparse, hashlib, json, re, time, urllib.parse, urllib.request
from urllib.error import HTTPError, URLError
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "assets/data/exercises.json"
OUT = ROOT / "assets/candidate_media"
API = "https://commons.wikimedia.org/w/api.php"
ALLOWED = ("cc0", "cc-by", "cc by", "cc-by-sa", "cc by-sa", "public domain", "pd-")
UA = "REP-X-personal-offline-exercise-guide/1.0 (asset licence review; contact via project README)"

def request(url):
    for attempt in range(3):
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        try:
            with urllib.request.urlopen(req, timeout=20) as response: return response.read()
        except HTTPError as exc:
            if exc.code == 429 and attempt < 2:
                time.sleep(min(int(exc.headers.get("Retry-After", "2")), 30))
                continue
            if attempt == 2: raise
        except (URLError, TimeoutError):
            if attempt == 2: raise
            time.sleep(2 ** attempt)

def file_extension(blob):
    if blob.startswith(b"\x89PNG\r\n\x1a\n"): return ".png"
    if blob.startswith(b"\xff\xd8"): return ".jpg"
    if blob.startswith((b"GIF87a", b"GIF89a")): return ".gif"
    if blob.startswith(b"RIFF") and blob[8:12] == b"WEBP": return ".webp"
    return None

def main():
    parser=argparse.ArgumentParser(); parser.add_argument("--retry-failed",action="store_true",help="retry records that had a prior acquisition error")
    args=parser.parse_args()
    items = json.loads(DATA.read_text(encoding="utf-8")); OUT.mkdir(parents=True, exist_ok=True)
    report_path=ROOT/"assets/data/media_acquisition_report.json"
    prior={}
    if args.retry_failed and report_path.exists():
        prior={r["id"]:r for r in json.loads(report_path.read_text(encoding="utf-8")) if r.get("error")}
    report, hashes = [], set()
    for item in items:
        if args.retry_failed and item["id"] not in prior:
            report.append(prior.get(item["id"],{"id":item["id"],"exercise":item["name"],"status":"not retried","candidates":[]})); continue
        names=[item["name"],*item.get("alternative_names",[])]
        query=" OR ".join(f'"{n}"' for n in names)
        q = urllib.parse.urlencode({"action":"query","format":"json","generator":"search","gsrsearch":f'filetype:bitmap ({query})',"gsrnamespace":6,"gsrlimit":5,"prop":"imageinfo","iiprop":"url|extmetadata","iiurlwidth":1200})
        row = {"id":item["id"],"exercise":item["name"],"status":"missing","candidates":[]}
        try:
            data=json.loads(request(API+"?"+q)); pages=(data.get("query",{}).get("pages",{}) or {}).values()
            for page in pages:
                info=(page.get("imageinfo") or [{}])[0]; meta=info.get("extmetadata",{})
                licence=re.sub("<[^>]*>","",meta.get("LicenseShortName",{}).get("value","" )).strip()
                if not any(x in licence.lower() for x in ALLOWED): continue
                url=info.get("thumburl") or info.get("url")
                if not url: continue
                blob=request(url)
                ext=file_extension(blob)
                if len(blob)<4096 or ext is None: continue
                digest=hashlib.sha256(blob).hexdigest()
                if digest in hashes: continue
                hashes.add(digest)
                safe=re.sub(r"[^a-z0-9]+","_",page.get("title","candidate").lower()).strip("_")[:90]
                path=OUT/f"{item['id']}__{safe}{ext}"; path.write_bytes(blob)
                row["candidates"].append({"local_path":str(path.relative_to(ROOT)).replace("\\","/"),"source_page":"https://commons.wikimedia.org/wiki/"+urllib.parse.quote(page.get("title","")),"creator":re.sub("<[^>]*>","",meta.get("Artist",{}).get("value","unknown")).strip(),"licence":licence,"attribution":re.sub("<[^>]*>","",meta.get("Attribution",{}).get("value","")).strip(),"sha256":digest,"review_status":"not visually verified"})
            if row["candidates"]: row["status"]="candidate only — visual exercise match not verified"
        except Exception as exc: row["error"]=str(exc)
        report.append(row); time.sleep(1.0)
    report_path.write_text(json.dumps(report,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    print(f"Exercises: {len(items)}; verified media: 0; candidates: {sum(bool(r['candidates']) for r in report)}; see assets/data/media_acquisition_report.json")

if __name__=="__main__": main()
