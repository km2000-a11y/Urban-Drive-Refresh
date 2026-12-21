import re, json, numpy as np, tscn
import os
REPO=os.environ.get('URBAN_DRIVE_ROOT', os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')))
CARS = {
"Colossus Titan Max":("hummer_h1","2000 Hummer H1"),
"Colossus Behemoth":("hummer_h2","2003 Hummer H2"),
"Strandberg Colosso":("audi_q7","2008 Volvo XC90 V8"),
"Mir Cars Nightwolf":("lexus_lx470","2002 Lexus LX470"),
"Brutus Viper":("gt500","1967 Shelby GT500"),
"Mir Cars Hutch":("chevelle_ss","1972 Chevelle SS"),
"Straeda Volant":("cooper_s","2012 Mini Cooper S Cabrio"),
"Eisenach Bengal":("bmw_135","2007 BMW 130i"),
"Schroder Atrix Q32":("audi_tt","2004 Audi TT Roadster"),
"Berkshire Siamese":("jaguar_x_type","2005 Jaguar X-Type"),
"Mir Cars Goblin":("ford_mondeo","2003 Lincoln LS"),
"Brutus Miami":("mg_zt_260","2002 Cadillac Seville STS"),
"Kuro Vault":("lexus_ls430","1998 Lexus LS400"),
"Zenith Diplomat":("q45","1999 Infiniti Q45t"),
"Strandberg Regent":("e320","2006 Volvo S80 D5"),
"Berkshire Mocha":("jaguar_xj8_2006","2006 Jaguar XJ8"),
"Brutus Mammoth":("trailblazer_ss","2006 Chevrolet Trailblazer SS"),
"Strandberg Predator":("s60r","1996 Volvo 850R"),
"Zenith Stingray":("infiniti_m56","2003 Infiniti I35"),
"Kronstadt Atrocity":("ml_55","2001 Mercedes-Benz ML55 AMG"),
"Schroder Prince":("passat","2001 VW Passat W8"),
"Zenith Horizon":("nissan_350z","2003 Nissan 350Z"),
"Brutus Dragster":("lacrosse_super","2008 Pontiac Grand Prix GXP body, 2007 LaCrosse Super drivetrain"),
"Kestrel Seabird":("lotus_exige_s","2005 Lotus Exige"),
"Kuro Serenity":("lexus_sc","1999 Lexus SC400"),
"Kestrel Speedster":("morgan_aero_8","2001 Morgan Aero 8"),
"Berkshire Blunt":("jaguar_s_type_r","2003 Jaguar S-Type R"),
"Berkshire V12-S":("aston_db9","2005 Aston DB9"),
"Bartoli Cruiser":("4200_gt","2003 Maserati 4200"),
"Berkshire Tempest":("vanquish","2002 Aston Vanquish"),
"Brutus Venom":("corvette_z06","2007 Corvette Z06"),
"Kestrel Battleaxe":("sagaris","2005 TVR Sagaris"),
"Linetti Shepherd":("gallardo","2004 Gallardo"),
"Linetti Firestorm":("diablo_road","1997 Diablo Roadster"),
"Linetti Terror":("murcielago","2001 Murcielago"),
"Mir Cars Raptor":("saleen_s7","2004 Saleen S7"),
"Kestrel Guillotine":("tvr_tuscan","2002 TVR Tuscan"),
"Brutus Thunderbolt":("ford_cobra","2004 Shelby Cobra Concept"),
"Mir Cars Athletic C70":("zonda","2002 Pagani Zonda C12S"),
"Bartoli Track Cruiser":("mc12","2005 Maserati MC12"),
}
def nums(s): return [float(x) for x in re.findall(r'-?[\d.]+(?:e[-+]?\d+)?', s[s.find('(')+1:] if '(' in s else s)]
def xform(v):
    if v is None: return np.eye(4)
    n=nums(v); M=np.eye(4)
    M[:3,:3]=np.array(n[:9]).reshape(3,3)  # row-major rows
    M[:3,3]=n[9:12]; return M
# Godot Transform3D(xx, xy, xz, yx, yy, yz, zx, zy, zz, ox, oy, oz): basis rows? In Godot 4 text: Basis(x_axis..)?? handled by check below
def load(name):
    t=open(f'{REPO}/Cars/{name}.tscn').read()
    return t, tscn.parse(t)
def nodes(secs):
    out=[]
    for s in secs:
        if s['kind']!='node': continue
        nm=tscn.hattr(s['hdr'],'name'); par=tscn.hattr(s['hdr'],'parent'); typ=tscn.hattr(s['hdr'],'type')
        path = nm if par is None else (nm if par=='.' else par+'/'+nm)
        out.append(dict(name=nm,parent=par,type=typ,path=path,props=dict(s['props']),sec=s))
    return out
def subres(secs):
    d={}
    for s in secs:
        if s['kind']=='sub_resource':
            d[tscn.hattr(s['hdr'],'id')]=dict(type=tscn.hattr(s['hdr'],'type'),props=dict(s['props']))
    return d
def ext(secs):
    d={}
    for s in secs:
        if s['kind']=='ext_resource':
            d[tscn.hattr(s['hdr'],'id')]=dict(type=tscn.hattr(s['hdr'],'type'),path=tscn.hattr(s['hdr'],'path'))
    return d
def mesh_aabb(sr):
    p=sr['props']; t=sr['type']
    if t in('BoxMesh','PrismMesh'):
        sz=nums(p.get('size','Vector3(1,1,1)')) if 'size' in p else [1,1,1]
        if t=='PrismMesh' and 'size' not in p: sz=[1,1,1]
        return np.array(sz)
    if t=='CylinderMesh':
        r=max(float(p.get('top_radius',0.5)),float(p.get('bottom_radius',0.5))); h=float(p.get('height',2))
        return np.array([2*r,h,2*r])
    if t=='SphereMesh':
        r=float(p.get('radius',0.5)); h=float(p.get('height',1)); return np.array([2*r,h,2*r])
    if t=='CapsuleMesh':
        r=float(p.get('radius',0.5)); h=float(p.get('height',2)); return np.array([2*r,h,2*r])
    return None
def world(nlist, path):
    byp={n['path']:n for n in nlist}
    M=np.eye(4); parts=path.split('/')
    for i in range(len(parts)):
        n=byp['/'.join(parts[:i+1])]; M=M@xform(n['props'].get('transform'))
    return M
