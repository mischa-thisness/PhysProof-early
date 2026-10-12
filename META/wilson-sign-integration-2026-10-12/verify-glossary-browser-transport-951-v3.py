"""Browser-only exact Cloudflare JSD/beacon insertions, each at most once, either order.

Raw equality remains distinct from underlying Worker-body equality. Zero insertions
requires exact raw equality. Otherwise permit only the complete observed JSD and/or
exact literal beacon (with newline), each at most once, in either order immediately
before the final body/html close. JSD ray matches cf-ray and its timestamp may lag
HTTP Date by0..2 seconds. Beacon-only has no inferred JSD timestamp.
"""
import base64, datetime, email.utils, hashlib, json, re, sys
TEMPLATE = b'<script>(function(){function c(){var b=a.contentDocument||(a.contentWindow&&a.contentWindow.document);if(b){var d=b.createElement(\'script\');d.innerHTML="window.__CF$cv$params={r:\'{RAY}\',t:\'{TIME}\'};var a=document.createElement(\'script\');a.src=\'/cdn-cgi/challenge-platform/scripts/jsd/main.js\';document.getElementsByTagName(\'head\')[0].appendChild(a);";b.getElementsByTagName(\'head\')[0].appendChild(d)}}if(document.body){var a=document.createElement(\'iframe\');a.height=1;a.width=1;a.style.position=\'absolute\';a.style.top=0;a.style.left=0;a.style.border=\'none\';a.style.visibility=\'hidden\';document.body.appendChild(a);if(\'loading\'!==document.readyState)c();else if(window.addEventListener)document.addEventListener(\'DOMContentLoaded\',c);else{var e=document.onreadystatechange||function(){};document.onreadystatechange=function(b){e(b);\'loading\'!==document.readyState&&(document.onreadystatechange=e,c())}}}})();</script>'
BEACON = b'<script type="module" src="https://static.cloudflareinsights.com/beacon.min.js/v4bc70e2c01a94c73b74392e4234840661791215815920" integrity="sha512-L0ha0OXavK/8okipN9F8BtP84dg9DUhPERbBXzwI6dgTA55d2+yweo3pn5CSFYs45/r8md2+xvUPtTdvTNRfjA==" data-cf-beacon=\'{"version":"2024.11.0","token":"1bdcf9e4c8474019a89b508e0f635c6d","r":1,"spa":2}\' crossorigin="anonymous"></script>\n'
BEACON_SHA256 = '5ef06a05ece583123cfed632f1c0a2cfec9290db980de71cce5880000211ff03'
CLOSE = b'</body></html>'
PATTERN = re.compile(re.escape(TEMPLATE).replace(re.escape(b'{RAY}'), rb'(?P<ray>[0-9a-f]{16})').replace(re.escape(b'{TIME}'), rb'(?P<stamp>[A-Za-z0-9+/]+={0,2})'))

def sha(data): return hashlib.sha256(data).hexdigest()
def require(ok, message):
    if not ok: raise ValueError(message)

def verify(expected, public, headers):
    require(isinstance(expected,bytes) and isinstance(public,bytes), 'Byte strings required')
    out = {'raw_equal':public == expected, 'underlying_worker_body_equal':False,
           'expected_sha256':sha(expected), 'public_sha256':sha(public),
           'expected_bytes':len(expected), 'public_bytes':len(public),
           'policy':'exact bytes or exact observed JSD and/or literal beacon, each at most once in either order; JSD Date lag0..2 seconds',
           'allowed_beacon_sha256':BEACON_SHA256, 'normalization_applied':False}
    if public == expected:
        out.update(underlying_worker_body_equal=True, normalized_sha256=sha(public), insertion_bytes=0,
                   insertion_sha256=sha(b''), insertion_count=0, insertion_order=[], transformation='none')
        return out, public, b''
    require(expected.endswith(CLOSE) and expected.count(CLOSE)==1, 'Expected unique final body/html close required')
    prefix=expected[:-len(CLOSE)]
    require(public.startswith(prefix) and public.endswith(CLOSE), 'Non-insertion HTML bytes differ')
    insertion=public[len(prefix):-len(CLOSE)]
    require(sha(BEACON)==BEACON_SHA256, 'Pinned beacon literal changed')
    count=insertion.count(BEACON)
    require(count<=1, 'Duplicate beacon insertion')
    has_beacon=count==1
    if has_beacon:
        if insertion.startswith(BEACON):
            jsd=insertion[len(BEACON):]; order=['beacon']+(['jsd'] if jsd else [])
        elif insertion.endswith(BEACON):
            jsd=insertion[:-len(BEACON)]; order=['jsd','beacon']
        else:
            raise ValueError('Beacon must be one complete first or last insertion')
    else:
        jsd=insertion; order=['jsd']
    has_jsd=bool(jsd)
    require(has_jsd or has_beacon, 'Empty transformed insertion')
    match=PATTERN.fullmatch(jsd) if has_jsd else None
    require(not has_jsd or match is not None, 'Unrecognized or duplicated JSD insertion')
    require(all(isinstance(k,str) and isinstance(v,str) for k,v in headers.items()), 'String headers required')
    normalized_headers={k.lower():v.strip() for k,v in headers.items()}
    require(len(normalized_headers)==len(headers), 'Duplicate case-folded header names')
    require(normalized_headers.get('server','').lower()=='cloudflare', 'Cloudflare server header required')
    ray_header=normalized_headers.get('cf-ray','')
    require(re.fullmatch(r'[0-9a-f]{16}-[A-Z0-9]+',ray_header) is not None, 'Cloudflare cf-ray header required')
    if has_jsd:
        ray=match['ray'].decode('ascii')
        require(ray_header.split('-',1)[0]==ray, 'Insertion ray differs from response cf-ray')
        stamp=match['stamp']; decoded=base64.b64decode(stamp,validate=True)
        require(base64.b64encode(decoded)==stamp and re.fullmatch(rb'[0-9]{10}',decoded) is not None,
                'Non-canonical insertion timestamp')
        date=email.utils.parsedate_to_datetime(normalized_headers.get('date',''))
        require(date is not None and date.tzinfo is not None and date.utcoffset()==datetime.timedelta(0),
                'Aware UTC HTTP Date required')
        lag=date.timestamp()-int(decoded)
        require(0<=lag<=2, 'Insertion timestamp must lag HTTP Date by only0..2 seconds')
        out.update(response_date=normalized_headers['date'], insertion_unix_timestamp=int(decoded),
                   response_date_lag_seconds=lag)
    normalized=public[:len(prefix)]+public[-len(CLOSE):]
    require(normalized==expected, 'HTML bytes outside insertion differ')
    out.update(underlying_worker_body_equal=True, normalized_sha256=sha(normalized), normalization_applied=True,
               insertion_bytes=len(insertion), insertion_sha256=sha(insertion), insertion_count=len(order),
               insertion_order=order, jsd_present=has_jsd, beacon_present=has_beacon,
               jsd_sha256=sha(jsd) if has_jsd else None, beacon_sha256=BEACON_SHA256 if has_beacon else None,
               response_cf_ray=ray_header, transformation='complete exact observed Cloudflare insertion(s): '+','.join(order))
    return out,normalized,insertion

if __name__ == '__main__':
    request = json.load(sys.stdin)
    expected = base64.b64decode(request['expected_base64'],validate=True)
    public = base64.b64decode(request['public_base64'],validate=True)
    result, normalized, insertion = verify(expected, public, request['headers'])
    result.update(normalized_base64=base64.b64encode(normalized).decode(), insertion_base64=base64.b64encode(insertion).decode())
    print(json.dumps(result))
