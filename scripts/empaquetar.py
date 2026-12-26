"""Empaquetar scripts de PBW sobre una IPA local sin firma del mismo proyecto."""
import argparse,hashlib,struct,zipfile,pathlib,plistlib,datetime,subprocess,re,sys
from pathlib import Path
project=Path(__file__).resolve().parents[1]
cfg=(project/'export_presets.cfg').read_text()
def field(name):
    return re.search(r'^application/'+name+r'="([^"]+)"',cfg,re.M)[1]
release=field('short_version')
build=field('version')
def metadata():
    date=datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=-3))).strftime('%d/%m/%Y')
    tag=subprocess.run(['git','rev-parse','--short','HEAD'],cwd=project,capture_output=True,text=True).stdout.strip() if (project/'.git').is_dir() else ''
    label=f'PBW   {release}   •   build {build}   •   {date}'+('   •   '+tag if tag else '')
    (project/'version.gd').write_text('extends RefCounted\nconst TEXT="'+label+'"\n')
def parse(pck):
    assert pck[:4]==b'GDPC' and struct.unpack_from('<5I',pck,4)==(3,4,5,1,2)
    base,idx=struct.unpack_from('<QQ',pck,24)
    count,=struct.unpack_from('<I',pck,idx)
    idx+=4
    files={}
    for _ in range(count):
        size,=struct.unpack_from('<I',pck,idx)
        idx+=4
        key=pck[idx:idx+size].rstrip(b'\0').decode()
        idx+=size
        off,n,digest,flags=struct.unpack_from('<QQ16sI',pck,idx)
        idx+=36
        data=pck[base+off:base+off+n]
        assert not flags and hashlib.md5(data).digest()==digest and key not in files,key
        files[key]=data
    return files
def rebuild(d):
    files=parse(d)
    for p in project.glob('*.gd'):
        files[p.name]=p.read_bytes()
    base=struct.unpack_from('<Q',d,24)[0]
    out=bytearray(d[:base])
    index=bytearray(struct.pack('<I',len(files)))
    for key,b in sorted(files.items()):
        name=key.encode()
        name+=bytes(-len(name)%4)
        index+=struct.pack('<I',len(name))+name+struct.pack('<QQ16sI',len(out)-base,len(b),hashlib.md5(b).digest(),0)
        out+=b+bytes(-len(b)%16)
    struct.pack_into('<Q',out,32,len(out))
    out+=index
    assert parse(out)==files
    return out
def pack(src,dest):
    if src.resolve()==dest.resolve() or dest.exists():raise ValueError("Usá un nombre de salida nuevo")
    with zipfile.ZipFile(src) as zin:
        pl='Payload/pbw.app/Info.plist'
        pck='Payload/pbw.app/pbw.pck'
        assert not any('_CodeSignature' in s for s in zin.namelist())
        info=plistlib.loads(zin.read(pl))
        assert info['CFBundleIdentifier']==field('bundle_identifier') and info['CFBundleShortVersionString']=='0.3.0'
        info.update(CFBundleShortVersionString=release,CFBundleVersion=build)
        contents=rebuild(zin.read(pck))
        with zipfile.ZipFile(dest,'x') as zout:
            for i in zin.infolist():
                b=zin.read(i)
                if i.filename==pl:b=plistlib.dumps(info,fmt=plistlib.FMT_BINARY)
                if i.filename==pck:b=contents
                zout.writestr(i,b)
    with zipfile.ZipFile(dest) as z, zipfile.ZipFile(src) as ref:
        assert z.testzip() is None
        assert [x for x in z.namelist() if z.read(x)!=ref.read(x)] in ([pl,pck],[pck,pl])
        print(len(parse(z.read(pck))),"archivos PCK verificados",release,build)
        assert plistlib.loads(z.read(pl))==info
    print(hashlib.sha256(dest.read_bytes()).hexdigest(),dest)
if __name__=='__main__':
    if sys.argv[1:]==['--version']:metadata()
    elif len(sys.argv)==3:pack(Path(sys.argv[1]),Path(sys.argv[2]))
    else:raise SystemExit('python3 scripts/empaquetar.py PBW_0_3_0_LOCAL_SIN_FIRMAR.ipa salida.ipa')
